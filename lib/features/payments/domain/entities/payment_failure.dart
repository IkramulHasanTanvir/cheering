import 'package:cheering/core/errors/app_exception.dart';

/// Payment-specific reasons a request to start a payment can fail.
extension PaymentFailure on AppException {
  /// EPS did not respond. Nothing was charged; trying again may work.
  bool get isPaymentGatewayError => _code == 'PAYMENT_GATEWAY_ERROR';

  /// Online payment is switched off for now; offer cash on delivery.
  bool get isPaymentUnavailable => _code == 'PAYMENT_UNAVAILABLE';

  String? get _code => switch (this) {
    ServerException(:final code) => code,
    _ => null,
  };
}
