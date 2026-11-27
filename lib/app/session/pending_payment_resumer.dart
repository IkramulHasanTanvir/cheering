import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/payments/payments.dart';

/// Finishes an online payment the app lost track of, e.g. because the
/// customer paid on EPS's page and then closed the app.
///
/// Run once per signed-in session. A paid payment is announced on [paid] so
/// the UI can tell the customer their order exists.
final class PendingPaymentResumer {
  PendingPaymentResumer(this._payments);

  final PaymentsRepository _payments;
  final _paid = StreamController<OnlinePayment>.broadcast();
  OnlinePayment? _unannounced;

  /// Payments found paid while resuming.
  Stream<OnlinePayment> get paid => _paid.stream;

  /// A payment found paid before anyone listened to [paid] (resuming starts
  /// before the first frame). Returned once.
  OnlinePayment? takeUnannounced() {
    final payment = _unannounced;
    _unannounced = null;
    return payment;
  }

  /// Checks the pending payment, if any, and settles it. Returns how it
  /// ended, or null when there was nothing to do or the server could not be
  /// reached (it is then checked again next time).
  Future<OnlinePayment?> resume() async {
    final id = await _payments.pendingPaymentId();
    if (id == null) return null;

    final OnlinePayment payment;
    try {
      // Asks for up to a minute; settled answers clear the pending id.
      payment = await _payments.confirm(id).last;
    } on NetworkException {
      return null;
    } on TimeoutException {
      return null;
    } catch (_) {
      // Unknown to the server, or not this account's: nothing to finish.
      await _payments.forgetPendingPayment();
      return null;
    }

    if (!payment.status.isSettled) {
      // EPS has still not confirmed. The server keeps checking and creates
      // the order on its own; it shows up in the order list.
      await _payments.forgetPendingPayment();
    }
    if (payment.status == PaymentStatus.paid) {
      _paid.hasListener ? _paid.add(payment) : _unannounced = payment;
    }
    return payment;
  }

  /// Drops the pending payment, e.g. when the customer signs out.
  Future<void> forget() => _payments.forgetPendingPayment();

  @visibleForTesting
  Future<void> dispose() => _paid.close();
}
