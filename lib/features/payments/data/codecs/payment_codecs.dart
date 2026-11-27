import 'package:cheering/core/cache/json_codec.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/orders/orders_data.dart';
import 'package:cheering/features/payments/domain/entities/online_payment.dart';

/// JSON mapping for the payments API.
abstract final class PaymentCodecs {
  static const payment = JsonCodec<OnlinePayment>(
    decode: _payment,
    encode: _paymentJson,
  );

  static OnlinePayment _payment(Map<String, dynamic> json) => OnlinePayment(
    id: json.string('id'),
    status: status(json.string('status')),
    amount: json.number('amount'),
    redirectUrl: json.stringOrNull('redirect_url'),
    expiresAt: json.date('expires_at')?.toLocal(),
    failureReason: json.stringOrNull('failure_reason'),
    financialEntity: json.stringOrNull('financial_entity'),
    order: switch (json.object('order')) {
      final order? => OrderCodecs.detail.decode(order),
      null => null,
    },
  );

  static Map<String, dynamic> _paymentJson(OnlinePayment p) => {
    'id': p.id,
    'status': p.status.name.toUpperCase(),
    'amount': p.amount,
    'redirect_url': p.redirectUrl,
    'expires_at': p.expiresAt?.toUtc().toIso8601String(),
    'failure_reason': p.failureReason,
    'financial_entity': p.financialEntity,
    'order': switch (p.order) {
      final order? => OrderCodecs.detail.encode(order),
      null => null,
    },
  };

  /// `PAID` → [PaymentStatus.paid]. An unknown value counts as not yet
  /// confirmed, so the app keeps asking instead of giving up.
  static PaymentStatus status(String value) =>
      PaymentStatus.values.asNameMap()[value.toLowerCase()] ??
      PaymentStatus.initiated;
}
