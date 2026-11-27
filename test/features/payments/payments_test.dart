import 'package:cheering/core/cache/cache_keys.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/cache/cache_store.dart';
import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/payments/data/codecs/payment_codecs.dart';
import 'package:cheering/features/payments/data/repositories/remote_payments_repository.dart';
import 'package:cheering/features/payments/data/sources/payments_remote_source.dart';
import 'package:cheering/features/payments/data/sources/pending_payment_store.dart';
import 'package:cheering/features/payments/payments_domain.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers each request from a queue of JSON bodies (or failures), and
/// records what was sent.
final class _ScriptedApi implements IApiClient {
  _ScriptedApi(this.responses);

  final List<Object> responses;
  int calls = 0;
  String? lastPath;
  Object? lastBody;
  Map<String, dynamic>? lastHeaders;

  ApiResult<T> _next<T>(T Function(dynamic json) fromJson) {
    final next =
        responses[calls < responses.length ? calls : responses.length - 1];
    calls++;
    return next is AppException
        ? Failure(next)
        : Success(fromJson(next), statusCode: 200);
  }

  @override
  Future<ApiResult<T>> get<T>(
    String path, {
    required T Function(dynamic json) fromJson,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    dynamic cancelToken,
  }) async {
    lastPath = path;
    return _next(fromJson);
  }

  @override
  Future<ApiResult<T>> post<T>(
    String path, {
    required T Function(dynamic json) fromJson,
    dynamic body,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    dynamic cancelToken,
  }) async {
    lastPath = path;
    lastBody = body;
    lastHeaders = headers;
    return _next(fromJson);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _MemoryPending implements PendingPaymentStore {
  String? id;

  @override
  Future<String?> read() async => id;

  @override
  Future<void> save(String paymentId) async => id = paymentId;

  @override
  Future<void> clear() async => id = null;
}

/// A [MemoryCacheStore] that records which keys were evicted.
final class _RecordingStore implements CacheStore {
  final MemoryCacheStore _inner = MemoryCacheStore();
  final List<String> evicted = [];

  @override
  Future<void> evict(String key) {
    evicted.add(key);
    return _inner.evict(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _payment(String status, {Map<String, dynamic>? order}) => {
  'success': true,
  'data': {
    'id': 'p1',
    'status': status,
    'amount': 712.0,
    'redirect_url': 'https://sandboxpg.eps.com.bd/PG?data=x',
    'expires_at': '2026-11-03T15:10:00+00:00',
    'failure_reason': status == 'FAILED' ? 'Insufficient balance' : null,
    'financial_entity': status == 'PAID' ? 'BKash' : null,
    'order': order,
  },
};

const _order = {
  'id': 'o1',
  'order_number': 42,
  'status': 'PENDING',
  'restaurant_id': 'r1',
  'restaurant_name': 'Kolapata',
  'payment_method': 'EPS',
  'payment_status': 'PAID',
};

void main() {
  late _ScriptedApi api;
  late _MemoryPending pending;
  late _RecordingStore store;

  RemotePaymentsRepository repository(List<Object> responses) {
    api = _ScriptedApi(responses);
    pending = _MemoryPending();
    store = _RecordingStore();
    return RemotePaymentsRepository(
      PaymentsRemoteSource(api, platform: 'ANDROID'),
      pending,
      CacheService(store),
      pollInterval: Duration.zero,
      pollTimeout: const Duration(milliseconds: 50),
    );
  }

  group('PaymentCodecs', () {
    test('reads a paid payment with its order', () {
      final payment = PaymentCodecs.payment.decode(
        _payment('PAID', order: _order)['data'] as Map<String, dynamic>,
      );

      expect(payment.status, PaymentStatus.paid);
      expect(payment.amount, 712.0);
      expect(payment.financialEntity, 'BKash');
      expect(payment.order?.id, 'o1');
      expect(payment.order?.paymentMethod, 'EPS');
    });

    test('reads every status, and an unknown one as initiated', () {
      expect(PaymentCodecs.status('INITIATED'), PaymentStatus.initiated);
      expect(PaymentCodecs.status('FAILED'), PaymentStatus.failed);
      expect(PaymentCodecs.status('CANCELLED'), PaymentStatus.cancelled);
      expect(PaymentCodecs.status('EXPIRED'), PaymentStatus.expired);
      expect(PaymentCodecs.status('SOMETHING_NEW'), PaymentStatus.initiated);
    });

    test('round-trips through encode', () {
      final payment = PaymentCodecs.payment.decode(
        _payment('PAID', order: _order)['data'] as Map<String, dynamic>,
      );
      expect(
        PaymentCodecs.payment.decode(PaymentCodecs.payment.encode(payment)),
        payment,
      );
    });
  });

  group('startEps', () {
    test('sends the checkout choices with the platform and a key', () async {
      final repo = repository([_payment('INITIATED')]);

      final payment = await repo.startEps(
        const NewOnlinePayment(
          addressId: 'a1',
          promoCode: '',
          tip: 20,
          deliveryType: 'STANDARD',
        ),
      );

      expect(api.lastPath, '/payments/eps');
      expect(api.lastBody, {
        'address_id': 'a1',
        'tip': 20.0,
        'delivery_type': 'STANDARD',
        'platform': 'ANDROID',
      });
      expect(api.lastHeaders?['Idempotency-Key'], isNotEmpty);
      expect(payment.redirectUrl, startsWith('https://'));
      expect(await repo.pendingPaymentId(), 'p1');
    });

    test('keeps nothing pending when the server refuses', () async {
      final repo = repository([
        const BadRequestException('Add a phone number to pay online'),
      ]);

      await expectLater(
        repo.startEps(const NewOnlinePayment(addressId: 'a1')),
        throwsA(isA<BadRequestException>()),
      );
      expect(await repo.pendingPaymentId(), isNull);
    });
  });

  group('confirm', () {
    test('asks until paid, then forgets the payment and the cart', () async {
      final repo = repository([
        _payment('INITIATED'),
        _payment('INITIATED'),
        _payment('PAID', order: _order),
      ]);
      pending.id = 'p1';

      final answers = await repo.confirm('p1').toList();

      expect(answers.map((p) => p.status), [
        PaymentStatus.initiated,
        PaymentStatus.initiated,
        PaymentStatus.paid,
      ]);
      expect(api.lastPath, '/payments/p1');
      expect(pending.id, isNull);
      expect(store.evicted, [CacheKeys.cart.value]);
    });

    test('stops at a failure and keeps the cart', () async {
      final repo = repository([_payment('FAILED')]);
      pending.id = 'p1';

      final answers = await repo.confirm('p1').toList();

      expect(answers.single.status, PaymentStatus.failed);
      expect(answers.single.failureReason, 'Insufficient balance');
      expect(pending.id, isNull);
      expect(store.evicted, isEmpty);
    });

    test('gives up while still initiated, keeping it pending', () async {
      final repo = repository([_payment('INITIATED')]);
      pending.id = 'p1';

      final answers = await repo.confirm('p1').toList();

      expect(answers.last.status, PaymentStatus.initiated);
      expect(api.calls, greaterThan(1));
      expect(pending.id, 'p1');
    });

    test('rides out a dropped connection', () async {
      final repo = repository([
        const NetworkException(),
        _payment('PAID', order: _order),
      ]);

      final answers = await repo.confirm('p1').toList();

      expect(answers.single.status, PaymentStatus.paid);
    });

    test('throws when it never got an answer', () async {
      final repo = repository([const NetworkException()]);

      await expectLater(
        repo.confirm('p1').toList(),
        throwsA(isA<NetworkException>()),
      );
    });
  });

  group('PaymentFailure', () {
    test('tells the gateway and unavailable errors apart', () {
      const gateway = ServerException(
        "Payment service didn't respond",
        502,
        null,
        'PAYMENT_GATEWAY_ERROR',
      );
      const unavailable = ServerException(
        'Online payment is not available',
        503,
        null,
        'PAYMENT_UNAVAILABLE',
      );

      expect(gateway.isPaymentGatewayError, isTrue);
      expect(gateway.isPaymentUnavailable, isFalse);
      expect(unavailable.isPaymentUnavailable, isTrue);
      expect(const BadRequestException('x').isPaymentUnavailable, isFalse);
    });
  });
}
