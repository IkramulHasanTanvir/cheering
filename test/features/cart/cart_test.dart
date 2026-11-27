import 'dart:async';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/features/cart/data/codecs/cart_codecs.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';
import 'package:cheering/features/cart/domain/entities/checkout_summary.dart';
import 'package:cheering/features/cart/domain/repositories/cart_repository.dart';
import 'package:cheering/features/orders/orders.dart';
import 'package:cheering/features/payments/payments_domain.dart';
import 'package:flutter_test/flutter_test.dart';

CartItem _item(String lineId, int quantity, {double unitPrice = 100}) =>
    CartItem(
      lineId: lineId,
      menuItemId: 'm$lineId',
      name: 'Item $lineId',
      quantity: quantity,
      unitPrice: unitPrice,
      lineTotal: unitPrice * quantity,
    );

Cart _cart(List<CartItem> items) => Cart(
  id: 'c1',
  items: items,
  itemCount: items.fold(0, (s, i) => s + i.quantity),
  itemTotal: items.fold(0, (s, i) => s + i.lineTotal),
);

/// Server stand-in: applies quantity changes, optionally after a gate.
final class _FakeCartRepository implements CartRepository {
  _FakeCartRepository(this.server);

  Cart server;
  Completer<void>? gate;
  Object? error;
  final List<int> quantitiesSent = [];
  int summaryCalls = 0;

  @override
  Stream<Cart> watchCart() async* {
    yield server;
  }

  @override
  Future<Cart> setItemQuantity(
    String lineId,
    int quantity, {
    String? notes,
  }) async {
    quantitiesSent.add(quantity);
    await gate?.future;
    if (error != null) throw error!;
    return server = server.withItemQuantity(lineId, quantity);
  }

  @override
  Future<Cart> addItem(AddCartItem item) async => server;

  @override
  Future<Cart> removeItem(String lineId) async =>
      server = server.withItemQuantity(lineId, 0);

  @override
  Future<CheckoutSummary> checkoutSummary(CheckoutQuery query) async {
    summaryCalls++;
    return CheckoutSummary(
      itemTotal: summaryCalls * 100,
      promoCode: query.promoCode,
    );
  }
}

final class _FakeCreateOrder implements OrdersRepository {
  int calls = 0;
  final gate = Completer<void>();

  @override
  Future<OrderDetail> place(NewOrder order) async {
    calls++;
    await gate.future;
    return const OrderDetail(
      id: 'uuid-1',
      orderNumber: 1042,
      status: 'PLACED',
      restaurantId: 'r1',
      restaurantName: 'Pizza Place',
      itemCount: 1,
      grandTotal: 100,
      paymentMethod: 'COD',
      paymentStatus: 'PENDING',
      itemTotal: 100,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Starts payments and answers `confirm` with a scripted list of statuses.
final class _FakePayments implements PaymentsRepository {
  Object? startError;
  int starts = 0;
  NewOnlinePayment? started;
  List<OnlinePayment> answers = const [];
  Object? confirmError;

  @override
  Future<OnlinePayment> startEps(NewOnlinePayment request) async {
    starts++;
    started = request;
    if (startError case final error?) throw error;
    return const OnlinePayment(
      id: 'p1',
      status: PaymentStatus.initiated,
      redirectUrl: 'https://eps.test/pay',
    );
  }

  @override
  Stream<OnlinePayment> confirm(String paymentId) async* {
    for (final answer in answers) {
      yield answer;
    }
    if (confirmError case final error?) throw error;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

OnlinePayment _status(PaymentStatus status, {OrderDetail? order}) =>
    OnlinePayment(id: 'p1', status: status, order: order);

const _paidOrder = OrderDetail(
  id: 'uuid-2',
  orderNumber: 2001,
  status: 'PENDING',
  restaurantId: 'r1',
  restaurantName: 'Pizza Place',
  paymentMethod: 'EPS',
  paymentStatus: 'PAID',
);

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('Cart entity', () {
    test('withItemQuantity recalculates totals and removes at zero', () {
      final cart = _cart([_item('1', 1), _item('2', 2)]);

      final more = cart.withItemQuantity('1', 3);
      expect(more.itemCount, 5);
      expect(more.itemTotal, 500);

      final removed = cart.withItemQuantity('1', 0);
      expect(removed.items.map((i) => i.lineId), ['2']);
    });

    test('matches configuration regardless of add-on order', () {
      const item = CartItem(
        lineId: 'l',
        menuItemId: 'm',
        name: 'n',
        quantity: 1,
        unitPrice: 1,
        variantId: 'v',
        addOnIds: ['a', 'b'],
      );
      expect(item.matches('m', 'v', ['b', 'a']), isTrue);
      expect(item.matches('m', 'v', ['a']), isFalse);
      expect(item.matches('m', null, ['a', 'b']), isFalse);
    });
  });

  group('CartCodecs', () {
    test('an empty or partial payload decodes instead of throwing', () {
      final cart = CartCodecs.cart.decode(const {});
      expect(cart.isEmpty, isTrue);
      expect(cart.itemTotal, 0);

      final item = CartCodecs.cart.decode(const {
        'item_total': '12.5',
        'items': [
          {'id': 'l1', 'quantity': 2, 'add_ons': 'not a list'},
        ],
      });
      expect(item.itemTotal, 12.5);
      expect(item.items.single.quantity, 2);
    });

    test('round-trips through the cache format', () {
      final cart = _cart([_item('1', 2)]);
      expect(CartCodecs.cart.decode(CartCodecs.cart.encode(cart)), cart);
    });
  });

  group('CartBloc', () {
    late _FakeCartRepository repository;
    late CartBloc bloc;

    setUp(() {
      repository = _FakeCartRepository(_cart([_item('1', 1)]));
      bloc = CartBloc(repository);
    });
    tearDown(() => bloc.close());

    test('quantity changes show instantly and are confirmed', () async {
      repository.gate = Completer<void>();
      bloc
        ..add(const CartRequested())
        ..add(const CartItemQuantityChanged(lineId: '1', quantity: 2));
      await _settle();

      expect(bloc.state.cart!.items.single.quantity, 2, reason: 'optimistic');
      expect(bloc.state.isItemUpdating('1'), isTrue);

      repository.gate!.complete();
      await _settle();
      expect(bloc.state.cart!.items.single.quantity, 2);
      expect(bloc.state.isItemUpdating('1'), isFalse);
    });

    test('rapid taps reach the server in order and none is lost', () async {
      bloc.add(const CartRequested());
      await _settle();

      for (var q = 2; q <= 4; q++) {
        bloc.add(CartItemQuantityChanged(lineId: '1', quantity: q));
      }
      await _settle();
      await _settle();
      await _settle();

      expect(repository.quantitiesSent, [2, 3, 4]);
      expect(bloc.state.cart!.items.single.quantity, 4);
    });

    test('a failed change rolls back and reports the error', () async {
      bloc.add(const CartRequested());
      await _settle();
      repository.error = const NetworkException();

      bloc.add(const CartItemQuantityChanged(lineId: '1', quantity: 5));
      await _settle();

      expect(bloc.state.cart!.items.single.quantity, 1);
      expect(bloc.state.failure, isA<NetworkException>());
    });
  });

  group('CheckoutBloc', () {
    late _FakeCartRepository repository;
    late _FakeCreateOrder createOrder;
    late _FakePayments payments;
    late CheckoutBloc bloc;

    setUp(() {
      repository = _FakeCartRepository(_cart([]));
      createOrder = _FakeCreateOrder();
      payments = _FakePayments();
      bloc = CheckoutBloc(repository, createOrder, payments);
    });
    tearDown(() => bloc.close());

    test('every new checkout starts fresh (no stale bill or order)', () async {
      bloc.add(const CheckoutStarted('a1', promoCode: 'SAVE'));
      await _settle();
      bloc.add(const CheckoutOrderSubmitted());
      createOrder.gate.complete();
      await _settle();
      await _settle();
      expect(bloc.state.placedOrder?.displayNumber, '#1042');

      bloc.add(const CheckoutStarted('a1'));
      await _settle();

      expect(bloc.state.placedOrder, isNull);
      expect(bloc.state.query?.promoCode, isNull);
      expect(repository.summaryCalls, 2, reason: 'bill fetched again');
    });

    test('tapping "place order" twice creates one order', () async {
      bloc.add(const CheckoutStarted('a1'));
      await _settle();

      bloc
        ..add(const CheckoutOrderSubmitted())
        ..add(const CheckoutOrderSubmitted());
      await _settle();
      createOrder.gate.complete();
      await _settle();

      expect(createOrder.calls, 1);
    });

    test('tip and delivery changes keep the rest of the query', () async {
      bloc.add(const CheckoutStarted('a1', promoCode: 'SAVE'));
      await _settle();
      bloc.add(const CheckoutTipChanged(20));
      await _settle();

      expect(
        bloc.state.query,
        const CheckoutQuery(addressId: 'a1', promoCode: 'SAVE', tip: 20),
      );
    });

    group('online payment', () {
      Future<void> payOnline() async {
        bloc
          ..add(const CheckoutStarted('a1', promoCode: 'SAVE'))
          ..add(const CheckoutPaymentMethodChanged(PaymentMethods.online));
        await _settle();
        bloc.add(const CheckoutOrderSubmitted(specialInstructions: 'Ring'));
        await _settle();
      }

      test('starts a payment instead of placing an order', () async {
        await payOnline();

        expect(createOrder.calls, 0);
        expect(payments.started?.addressId, 'a1');
        expect(payments.started?.promoCode, 'SAVE');
        expect(payments.started?.specialInstructions, 'Ring');
        expect(bloc.state.paymentStep, OnlinePaymentStep.awaitingCustomer);
        expect(bloc.state.onlinePayment?.redirectUrl, 'https://eps.test/pay');
        expect(bloc.state.isBusy, isTrue);
      });

      test('paid: the order is placed', () async {
        payments.answers = [
          _status(PaymentStatus.initiated),
          _status(PaymentStatus.paid, order: _paidOrder),
        ];
        await payOnline();

        bloc.add(const CheckoutPaymentReturned());
        await _settle();
        await _settle();

        expect(bloc.state.placedOrder?.displayNumber, '#2001');
        expect(bloc.state.paymentStep, OnlinePaymentStep.none);
      });

      test('cancelled: back to checkout without an order', () async {
        payments.answers = [_status(PaymentStatus.cancelled)];
        await payOnline();

        bloc.add(const CheckoutPaymentReturned());
        await _settle();
        await _settle();

        expect(bloc.state.paymentStep, OnlinePaymentStep.notPaid);
        expect(bloc.state.placedOrder, isNull);
        expect(bloc.state.isBusy, isFalse);
      });

      test('no confirmation in time: still pending', () async {
        payments.answers = [_status(PaymentStatus.initiated)];
        await payOnline();

        bloc.add(const CheckoutPaymentReturned());
        await _settle();
        await _settle();

        expect(bloc.state.paymentStep, OnlinePaymentStep.stillPending);
      });

      test('no answer at all: still pending, not an error', () async {
        payments.confirmError = const NetworkException();
        await payOnline();

        bloc.add(const CheckoutPaymentReturned());
        await _settle();
        await _settle();

        expect(bloc.state.paymentStep, OnlinePaymentStep.stillPending);
      });

      test('a return without a started payment is ignored', () async {
        bloc.add(const CheckoutPaymentReturned());
        await _settle();

        expect(bloc.state.paymentStep, OnlinePaymentStep.none);
      });

      test('online payment unavailable: switches to cash', () async {
        payments.startError = const ServerException(
          'Online payment is not available',
          503,
          null,
          'PAYMENT_UNAVAILABLE',
        );
        await payOnline();

        expect(bloc.state.placeFailure?.isPaymentUnavailable, isTrue);
        expect(bloc.state.paymentMethod, PaymentMethods.cash);
        expect(bloc.state.paymentStep, OnlinePaymentStep.none);
      });

      test('a refused start keeps the method and reports it', () async {
        payments.startError = const BadRequestException(
          'Add a phone number to pay online',
        );
        await payOnline();

        expect(bloc.state.placeFailure?.message, contains('phone'));
        expect(bloc.state.paymentMethod, PaymentMethods.online);
      });
    });
  });
}
