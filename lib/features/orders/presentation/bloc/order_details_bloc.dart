import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/orders/domain/repositories/orders_repository.dart';
import 'package:cheering/features/orders/presentation/bloc/order_details_event.dart';
import 'package:cheering/features/orders/presentation/bloc/order_details_state.dart';

final class OrderDetailsBloc
    extends Bloc<OrderDetailsEvent, OrderDetailsState> {
  OrderDetailsBloc(this._orders) : super(const OrderDetailsState()) {
    on<OrderDetailsRequested>(_onRequested, transformer: restartable());
    on<OrderCancelled>(_onCancelled, transformer: droppable());
  }

  final OrdersRepository _orders;

  Future<void> _onRequested(
    OrderDetailsRequested event,
    Emitter<OrderDetailsState> emit,
  ) async {
    if (state.order == null) {
      emit(state.copyWith(status: OrderDetailsStatus.loading));
    }
    try {
      final order = await _orders.details(event.orderId);
      emit(state.copyWith(status: OrderDetailsStatus.success, order: order));
    } catch (error) {
      emit(
        state.copyWith(
          status: OrderDetailsStatus.failure,
          failure: AppException.from(error),
        ),
      );
    }
  }

  Future<void> _onCancelled(
    OrderCancelled event,
    Emitter<OrderDetailsState> emit,
  ) async {
    emit(state.copyWith(isCancelling: true));
    try {
      await _orders.cancel(event.orderId, event.reason);
      emit(state.copyWith(isCancelling: false, isCancelSuccess: true));
      add(OrderDetailsRequested(event.orderId));
    } catch (error) {
      emit(
        state.copyWith(
          isCancelling: false,
          cancelFailure: AppException.from(error),
        ),
      );
    }
  }
}
