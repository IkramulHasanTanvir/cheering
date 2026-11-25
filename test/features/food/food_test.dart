import 'dart:async';
import 'dart:convert';

import 'package:cheering/features/food/food.dart';
import 'package:cheering/features/food/presentation/bloc/item_details_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/item_details_event.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_list_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_list_event.dart';
import 'package:flutter_test/flutter_test.dart';

Restaurant _restaurant(String id) =>
    Restaurant.stub(id: id, name: 'R$id', minOrderAmount: 0, isOpen: true);

const _variants = [
  MenuVariant(
    id: 's',
    name: 'Small',
    price: 100,
    isDefault: true,
    isAvailable: true,
  ),
  MenuVariant(
    id: 'l',
    name: 'Large',
    price: 150,
    isDefault: false,
    isAvailable: true,
  ),
];

final class _FakeFood implements FoodRepository {
  final Map<String?, Completer<List<Restaurant>>> restaurantGates = {};
  final menuGate = Completer<List<MenuCategory>>();

  @override
  Stream<List<Restaurant>> watchRestaurants(RestaurantsQuery query) async* {
    yield await (restaurantGates[query.sort] ??= Completer()).future;
  }

  @override
  Stream<List<MenuCategory>> watchMenu(String restaurantId) async* {
    yield await menuGate.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('restaurant codec keeps hours and promotions through the cache', () {
    final restaurant = FoodCodecs.restaurant.decode({
      'id': 'r1',
      'name': 'Pizza',
      'rating_avg': '4.5',
      'business_hours': {
        'mon': {'is_open': true, 'opens_at': '10:00', 'closes_at': '22:00'},
      },
      'offers': [
        {
          'code': 'SAVE',
          'discount_value': 10,
          'valid_until': '2027-01-01T00:00:00.000',
        },
      ],
    });
    expect(restaurant.ratingAvg, 4.5);
    expect(restaurant.hasOffer, isTrue);
    expect(restaurant.businessHours?['mon']?.opensAt, '10:00');

    final cached = jsonDecode(
      jsonEncode(FoodCodecs.restaurant.encode(restaurant)),
    );
    expect(
      FoodCodecs.restaurant.decode(cached as Map<String, dynamic>),
      restaurant,
    );
  });

  test('a filter answered late cannot replace a newer filter', () async {
    final food = _FakeFood();
    final bloc = RestaurantListBloc(food)
      ..add(const RestaurantsRequested(RestaurantsQuery()));
    await _settle();

    bloc.add(
      const RestaurantFilterApplied(
        index: 2,
        filter: RestaurantsQuery(sort: 'prep_time'),
      ),
    );
    await _settle();
    food.restaurantGates['prep_time']!.complete([_restaurant('fast')]);
    await _settle();
    food.restaurantGates[null]!.complete([_restaurant('stale')]);
    await _settle();

    expect(bloc.state.restaurants.single.id, 'fast');
    expect(bloc.state.selectedFilterIndex, 2);
    await bloc.close();
  });

  test('item details keeps the user\'s choice when the menu arrives', () async {
    final food = _FakeFood();
    const partial = MenuItem(
      id: 'pizza',
      name: 'Pizza',
      basePrice: 100,
      isAvailable: true,
      restaurantId: 'r1',
    );
    final bloc = ItemDetailsBloc(food, partial);
    expect(bloc.state.isLoading, isTrue);

    bloc.add(
      const AddOnToggled(
        MenuAddOn(id: 'cheese', name: 'Cheese', price: 20, isAvailable: true),
      ),
    );
    await _settle();

    food.menuGate.complete([
      const MenuCategory(
        id: 'c',
        name: 'Pizzas',
        sortOrder: 0,
        items: [
          MenuItem(
            id: 'pizza',
            name: 'Pizza',
            basePrice: 100,
            isAvailable: true,
            restaurantId: 'r1',
            variants: _variants,
          ),
        ],
      ),
    ]);
    await _settle();
    await _settle();

    expect(bloc.state.isLoading, isFalse);
    expect(bloc.state.menuItem.variants, _variants);
    expect(bloc.state.selectedAddOns.single.id, 'cheese', reason: 'kept');
    await bloc.close();
  });
}
