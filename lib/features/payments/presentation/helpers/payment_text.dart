import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/features/payments/domain/entities/online_payment.dart';
import 'package:cheering/features/payments/domain/entities/payment_failure.dart';

/// User-facing text for a failed request to start or place a payment.
extension PaymentFailureText on AppException {
  /// Like [AppExceptionText.localized], but names the EPS errors instead of
  /// the generic "something went wrong".
  String paymentLocalized(AppLocalizations l10n) {
    if (isPaymentUnavailable) return l10n.paymentUnavailable;
    if (isPaymentGatewayError) return l10n.paymentGatewayError;
    return localized(l10n);
  }
}

/// Why an online payment ended without an order.
extension UnpaidPaymentText on OnlinePayment {
  String unpaidMessage(AppLocalizations l10n) => switch (status) {
    PaymentStatus.failed => switch (failureReason) {
      final reason? when reason.isNotEmpty => l10n.paymentFailedReason(reason),
      _ => l10n.paymentFailed,
    },
    PaymentStatus.cancelled => l10n.paymentCancelled,
    PaymentStatus.expired => l10n.paymentExpired,
    PaymentStatus.initiated ||
    PaymentStatus.paid => l10n.paymentPendingUpdateShortly,
  };
}
