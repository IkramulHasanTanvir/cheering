import 'package:cheering/core/cache/cache_keys.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/features/payments/data/sources/payments_remote_source.dart';
import 'package:cheering/features/payments/data/sources/pending_payment_store.dart';
import 'package:cheering/features/payments/domain/entities/online_payment.dart';
import 'package:cheering/features/payments/domain/repositories/payments_repository.dart';

final class RemotePaymentsRepository implements PaymentsRepository {
  const RemotePaymentsRepository(
    this._source,
    this._pending,
    this._cache, {
    this.pollInterval = const Duration(seconds: 3),
    this.pollTimeout = const Duration(minutes: 1),
  });

  final PaymentsRemoteSource _source;
  final PendingPaymentStore _pending;
  final CacheService _cache;

  /// How often [confirm] asks while EPS has not confirmed.
  final Duration pollInterval;

  /// How long [confirm] keeps asking.
  final Duration pollTimeout;

  @override
  Future<OnlinePayment> startEps(NewOnlinePayment request) async {
    final payment = (await _source.startEps(request)).getOrThrow();
    await _pending.save(payment.id);
    return payment;
  }

  @override
  Future<OnlinePayment> status(String paymentId) async {
    final payment = (await _source.status(paymentId)).getOrThrow();
    if (payment.status.isSettled) await _settled(payment);
    return payment;
  }

  @override
  Stream<OnlinePayment> confirm(String paymentId) async* {
    final deadline = DateTime.now().add(pollTimeout);
    Object? lastError;
    var answered = false;
    while (true) {
      try {
        final payment = await status(paymentId);
        answered = true;
        yield payment;
        if (payment.status.isSettled) return;
      } catch (error) {
        // A dropped connection mid-wait is not a verdict: keep asking.
        lastError = error;
      }
      if (!DateTime.now().add(pollInterval).isBefore(deadline)) break;
      await Future<void>.delayed(pollInterval);
    }
    // Never got an answer at all: let the caller show the error.
    if (!answered && lastError != null) throw lastError;
  }

  @override
  Future<String?> pendingPaymentId() => _pending.read();

  @override
  Future<void> forgetPendingPayment() => _pending.clear();

  Future<void> _settled(OnlinePayment payment) async {
    await _pending.clear();
    // Paid: the server turned the cart into an order and emptied it.
    if (payment.status == PaymentStatus.paid) {
      await _cache.evict(CacheKeys.cart);
    }
  }
}
