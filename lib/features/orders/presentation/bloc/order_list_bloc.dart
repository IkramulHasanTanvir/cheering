import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/orders/domain/repositories/orders_repository.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_event.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_state.dart';

/// One screen's order list. Switching tabs cancels the previous load, so a
/// slow response for an old tab can never replace the new tab's orders.
final class OrderListBloc extends Bloc<OrderListEvent, OrderListState> {
  OrderListBloc(this._orders) : super(const OrderListState()) {
    on<OrdersRequested>(_onRequested, transformer: restartable());
  }

  final OrdersRepository _orders;

  Future<void> _onRequested(
    OrdersRequested event,
    Emitter<OrderListState> emit,
  ) async {
    final sameQuery = event.query == state.query && state.orders.isNotEmpty;
    // A pull-to-refresh keeps the list on screen; a new tab shows a loader.
    emit(
      OrderListState(
        status: sameQuery ? state.status : OrderListStatus.loading,
        orders: sameQuery ? state.orders : const [],
        query: event.query,
      ),
    );

    await emit.forEach<List<Order>>(
      _orders.watchOrders(event.query),
      onData: (orders) => OrderListState(
        status: OrderListStatus.success,
        orders: orders,
        query: event.query,
      ),
      onError: (error, _) => OrderListState(
        status: OrderListStatus.failure,
        orders: state.orders,
        query: event.query,
        failure: AppException.from(error),
      ),
    );
  }
}
