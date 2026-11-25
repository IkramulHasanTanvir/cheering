import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/tracking/data/codecs/tracking_codecs.dart';
import 'package:cheering/features/tracking/domain/entities/order_tracking.dart';

final class TrackingRemoteSource {
  const TrackingRemoteSource(this._client);

  final IApiClient _client;

  Future<ApiResult<OrderTracking>> tracking(String orderId) => _client.get(
    ApiEndpoints.orderTracking(orderId),
    fromJson: (json) => TrackingCodecs.tracking.decode(
      (json as Map<String, dynamic>).object('data') ?? const {},
    ),
  );
}
