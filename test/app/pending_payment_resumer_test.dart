import 'package:cheering/app/session/pending_payment_resumer.dart';
import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/payments/payments_domain.dart';
import 'package:flutter_test/flutter_test.dart';

/// A pending id and a scripted `confirm` answer.
final class _FakePayments implements PaymentsRepository {
  String? pending;
  List<OnlinePayment> answers = const [];
  Object? error;
  int confirms = 0;

  @override
  Future<String?> pendingPaymentId() async => pending;

  @override
  Future<void> forgetPendingPayment() async => pending = null;

  @override
  Stream<OnlinePayment> confirm(String paymentId) async* {
    confirms++;
    for (final answer in answers) {
      // The real repository forgets a payment once it settles.
      if (answer.status.isSettled) pending = null;
      yield answer;
    }
    if (error case final error?) throw error;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

OnlinePayment _payment(PaymentStatus status) =>
    OnlinePayment(id: 'p1', status: status);

void main() {
  late _FakePayments payments;
  late PendingPaymentResumer resumer;

  setUp(() {
    payments = _FakePayments();
    resumer = PendingPaymentResumer(payments);
  });
  tearDown(() => resumer.dispose());

  test('does nothing without a pending payment', () async {
    expect(await resumer.resume(), isNull);
    expect(payments.confirms, 0);
  });

  test('a paid payment is announced to a listener', () async {
    payments
      ..pending = 'p1'
      ..answers = [_payment(PaymentStatus.paid)];
    final announced = <OnlinePayment>[];
    final subscription = resumer.paid.listen(announced.add);

    final result = await resumer.resume();
    await Future<void>.delayed(Duration.zero);

    expect(result?.status, PaymentStatus.paid);
    expect(announced.single.id, 'p1');
    expect(resumer.takeUnannounced(), isNull);
    expect(payments.pending, isNull);
    await subscription.cancel();
  });

  test('a paid payment found before anyone listens is kept once', () async {
    payments
      ..pending = 'p1'
      ..answers = [_payment(PaymentStatus.paid)];

    await resumer.resume();

    expect(resumer.takeUnannounced()?.id, 'p1');
    expect(resumer.takeUnannounced(), isNull);
  });

  test('still unconfirmed: forgotten, the server finishes it', () async {
    payments
      ..pending = 'p1'
      ..answers = [_payment(PaymentStatus.initiated)];

    final result = await resumer.resume();

    expect(result?.status, PaymentStatus.initiated);
    expect(payments.pending, isNull);
    expect(resumer.takeUnannounced(), isNull);
  });

  test('offline: kept for the next start', () async {
    payments
      ..pending = 'p1'
      ..error = const NetworkException();

    expect(await resumer.resume(), isNull);
    expect(payments.pending, 'p1');
  });

  test('unknown to the server: forgotten', () async {
    payments
      ..pending = 'p1'
      ..error = const NotFoundException();

    expect(await resumer.resume(), isNull);
    expect(payments.pending, isNull);
  });

  test('forget drops the pending payment', () async {
    payments.pending = 'p1';

    await resumer.forget();

    expect(payments.pending, isNull);
  });
}
