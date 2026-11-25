import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/tracking/domain/entities/order_tracking.dart';
import 'package:cheering/features/tracking/domain/repositories/tracking_repository.dart';
import 'package:cheering/features/tracking/presentation/bloc/order_tracking_event.dart';
import 'package:cheering/features/tracking/presentation/bloc/order_tracking_state.dart';

/// Live order tracking for one screen. Closing the screen closes the bloc,
/// which stops the refreshes.
final class OrderTrackingBloc
    extends Bloc<OrderTrackingEvent, OrderTrackingState> {
  OrderTrackingBloc(this._tracking) : super(const OrderTrackingState()) {
    on<OrderTrackingRequested>(_onRequested, transformer: restartable());
  }

  final TrackingRepository _tracking;

  Future<void> _onRequested(
    OrderTrackingRequested event,
    Emitter<OrderTrackingState> emit,
  ) async {
    if (state.tracking == null) {
      emit(const OrderTrackingState(status: OrderTrackingStatus.loading));
    }
    await emit.forEach<OrderTracking>(
      _tracking.watchTracking(event.orderId),
      onData: (tracking) => OrderTrackingState(
        status: OrderTrackingStatus.success,
        tracking: tracking,
      ),
      onError: (error, _) => OrderTrackingState(
        status: state.tracking == null
            ? OrderTrackingStatus.failure
            : state.status,
        tracking: state.tracking,
        failure: AppException.from(error),
      ),
    );
  }
}
