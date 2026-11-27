import 'dart:async';
import 'dart:convert';

import 'package:cheering/features/orders/domain/entities/order_requests.dart';
import 'package:cheering/features/orders/orders.dart';
import 'package:cheering/features/orders/presentation/bloc/order_details_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/order_details_event.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_event.dart';
import 'package:cheering/features/orders/presentation/bloc/rate_order_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/rate_order_event.dart';
import 'package:cheering/features/orders/presentation/bloc/rate_order_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cheering/features/orders/data/codecs/orders_query_params.dart';

Order _order(String id, String status) => Order(
  id: id,
  orderNumber: 1,
  status: status,
  restaurantId: 'r',
  restaurantName: 'R',
);

final class _FakeOrders implements OrdersRepository {
  final Map<String?, Completer<List<Order>>> gates = {};
  int cancelCalls = 0;
  Completer<void>? cancelGate;
  OrderReview? reviewed;

  @override
  Stream<List<Order>> watchOrders(OrdersQuery query) async* {
    yield await (gates[query.statusFilter] ??= Completer()).future;
  }

  @override
  Future<void> cancel(String orderId, String reason) async {
    cancelCalls++;
    await cancelGate?.future;
  }

  @override
  Future<OrderDetail> details(String orderId) async => OrderDetail(
    id: orderId,
    orderNumber: 1,
    status: 'CANCELLED',
    restaurantId: 'r',
    restaurantName: 'R',
  );

  @override
  Future<void> review(OrderReview review) async => reviewed = review;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('OrderCodecs', () {
    final json = {
      'id': 'o1',
      'order_number': 7,
      'status': 'OUT_FOR_DELIVERY',
      'restaurant_id': 'r1',
      'restaurant_name': 'Pizza',
      'placed_at': '2026-01-01T10:00:00Z',
      'rider': {'id': 'x', 'full_name': 'Karim', 'rating_avg': 4.8},
      'items': [
        {'id': 'i1', 'name': 'Pizza', 'quantity': 2},
      ],
      'timeline': [
        {'status': 'PLACED', 'at': '2026-01-01T10:00:00Z'},
        {'status': 'BROKEN', 'at': 'not a date'},
      ],
    };

    test('an order with a rider can be cached (used to throw)', () {
      final order = OrderCodecs.order.decode(json);
      expect(order.rider?.name, 'Karim');

      // The cache stores jsonEncode(encode(order)); this used to fail because
      // the Rider object itself was put into the map.
      final stored = jsonEncode(OrderCodecs.order.encode(order));
      final restored = OrderCodecs.order.decode(
        jsonDecode(stored) as Map<String, dynamic>,
      );
      expect(restored, order);
    });

    test('a timeline entry with a bad date is skipped, not fatal', () {
      final detail = OrderCodecs.detail.decode(json);
      expect(detail.timeline.map((t) => t.status), ['PLACED']);
      expect(detail.items.single.quantity, 2);
    });
  });

  test('OrdersQuery only sends filters that are set', () {
    expect(const OrdersQuery().toMap(), {'limit': 20, 'offset': 0});
    expect(
      const OrdersQuery(statusFilter: 'ACTIVE').toMap()['status_filter'],
      'ACTIVE',
    );
  });

  test('switching tabs drops the slower previous tab', () async {
    final repository = _FakeOrders();
    final bloc = OrderListBloc(repository);

    bloc.add(const OrdersRequested(OrdersQuery(statusFilter: 'ALL')));
    await _settle();
    bloc.add(const OrdersRequested(OrdersQuery(statusFilter: 'ACTIVE')));
    await _settle();

    repository.gates['ACTIVE']!.complete([_order('a', 'ACTIVE')]);
    await _settle();
    // The old tab answers late; it must not replace the active tab's list.
    repository.gates['ALL']!.complete([_order('x', 'ALL')]);
    await _settle();

    expect(bloc.state.query.statusFilter, 'ACTIVE');
    expect(bloc.state.orders.single.id, 'a');
    await bloc.close();
  });

  test('cancelling twice sends one request', () async {
    final repository = _FakeOrders()..cancelGate = Completer<void>();
    final bloc = OrderDetailsBloc(repository);

    bloc
      ..add(const OrderCancelled(orderId: 'o1', reason: 'changed mind'))
      ..add(const OrderCancelled(orderId: 'o1', reason: 'changed mind'));
    await _settle();
    repository.cancelGate!.complete();
    await _settle();
    await _settle();

    expect(repository.cancelCalls, 1);
    expect(bloc.state.isCancelSuccess, isTrue);
    expect(bloc.state.order?.status, 'CANCELLED');
    await bloc.close();
  });

  group('RateOrderBloc', () {
    test('requires a restaurant rating', () async {
      final bloc = RateOrderBloc(_FakeOrders());
      bloc.add(const ReviewSubmitted(orderId: 'o1', hasRider: false));
      await _settle();

      expect(bloc.state.status, RateOrderStatus.failure);
      expect(bloc.state.problem, ReviewProblem.restaurantRatingMissing);
      await bloc.close();
    });

    test('sends ratings and a trimmed comment', () async {
      final repository = _FakeOrders();
      final bloc = RateOrderBloc(repository)
        ..add(const RestaurantRatingChanged(5))
        ..add(const RiderRatingChanged(4))
        ..add(const ReviewCommentChanged('  great  '))
        ..add(const ReviewSubmitted(orderId: 'o1', hasRider: true));
      await _settle();
      await _settle();

      expect(
        repository.reviewed,
        const OrderReview(
          orderId: 'o1',
          restaurantRating: 5,
          riderRating: 4,
          comment: 'great',
        ),
      );
      expect(bloc.state.status, RateOrderStatus.success);
      await bloc.close();
    });
  });
}
