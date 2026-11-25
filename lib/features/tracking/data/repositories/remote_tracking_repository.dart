import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/features/tracking/data/sources/tracking_remote_source.dart';
import 'package:cheering/features/tracking/domain/entities/order_tracking.dart';
import 'package:cheering/features/tracking/domain/repositories/tracking_repository.dart';

final class RemoteTrackingRepository implements TrackingRepository {
  const RemoteTrackingRepository(
    this._source, {
    this.refreshEvery = const Duration(seconds: 15),
  });

  final TrackingRemoteSource _source;

  /// How often an order in progress is refreshed.
  final Duration refreshEvery;

  @override
  Stream<OrderTracking> watchTracking(String orderId) async* {
    // The first load must succeed; later refresh failures (a brief network
    // drop) only skip that round and keep the last known position.
    var tracking = (await _source.tracking(orderId)).getOrThrow();
    yield tracking;
    while (!tracking.isFinished) {
      await Future<void>.delayed(refreshEvery);
      final next = await _source.tracking(orderId);
      if (next case Success(:final data) when data != tracking) {
        tracking = data;
        yield tracking;
      }
    }
  }
}
