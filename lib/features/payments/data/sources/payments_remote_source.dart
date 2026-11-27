import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/payments/data/codecs/payment_codecs.dart';
import 'package:cheering/features/payments/domain/entities/online_payment.dart';

final class PaymentsRemoteSource {
  PaymentsRemoteSource(this._client, {String? platform})
    : _platform = platform ?? _currentPlatform();

  final IApiClient _client;

  /// `ANDROID`, `IOS` or `WEB`, sent so the server can pick EPS's return
  /// behaviour for this app.
  final String _platform;

  Future<ApiResult<OnlinePayment>> startEps(NewOnlinePayment request) =>
      _client.post(
        ApiEndpoints.epsPayments,
        body: {
          'address_id': request.addressId,
          if (request.promoCode case final code? when code.isNotEmpty)
            'promo_code': code,
          'tip': ?request.tip,
          if (request.deliveryType case final type? when type.isNotEmpty)
            'delivery_type': type,
          'special_instructions': ?request.specialInstructions,
          'scheduled_for': ?request.scheduledFor?.toUtc().toIso8601String(),
          'platform': _platform,
        },
        // A new key per tap; lets the server recognise a retry of the same
        // request.
        headers: {'Idempotency-Key': const Uuid().v4()},
        fromJson: (json) => PaymentCodecs.payment.decode(_data(json)),
      );

  Future<ApiResult<OnlinePayment>> status(String paymentId) => _client.get(
    ApiEndpoints.payment(paymentId),
    fromJson: (json) => PaymentCodecs.payment.decode(_data(json)),
  );

  static Map<String, dynamic> _data(dynamic json) =>
      (json as Map<String, dynamic>).object('data') ?? const {};

  static String _currentPlatform() {
    if (kIsWeb) return 'WEB';
    return defaultTargetPlatform == TargetPlatform.iOS ? 'IOS' : 'ANDROID';
  }
}
