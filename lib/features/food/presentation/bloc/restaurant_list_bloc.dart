import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';
import 'package:cheering/features/food/domain/repositories/food_repository.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_list_event.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_list_state.dart';

final class RestaurantListBloc
    extends Bloc<RestaurantListEvent, RestaurantListState> {
  RestaurantListBloc(this._food) : super(const RestaurantListState()) {
    on<RestaurantListEvent>(_onChanged, transformer: restartable());
  }

  final FoodRepository _food;

  Future<void> _onChanged(
    RestaurantListEvent event,
    Emitter<RestaurantListState> emit,
  ) async {
    final base = switch (event) {
      RestaurantsRequested(:final query) => query,
      _ => state.baseQuery,
    };
    if (base == null) return;

    final (query, filterIndex) = switch (event) {
      RestaurantsRequested() => (base, null),
      RestaurantsRefreshed() => (
        state.query ?? base,
        state.selectedFilterIndex,
      ),
      RestaurantFilterApplied(index: final index?, filter: final filter?) => (
        base.copyWith(
          maxDeliveryFee: filter.maxDeliveryFee,
          minRating: filter.minRating,
          sort: filter.sort ?? base.sort,
        ),
        index,
      ),
      RestaurantFilterApplied() => (base, null),
    };

    emit(
      RestaurantListState(
        // A first load shows a loader; refreshes and filters keep the list.
        status: event is RestaurantsRequested
            ? RestaurantListStatus.loading
            : state.status,
        restaurants: event is RestaurantsRequested
            ? const []
            : state.restaurants,
        selectedFilterIndex: filterIndex,
        baseQuery: base,
        query: query,
      ),
    );

    await emit.forEach<List<Restaurant>>(
      _food.watchRestaurants(query),
      onData: (restaurants) => RestaurantListState(
        status: RestaurantListStatus.success,
        restaurants: restaurants,
        selectedFilterIndex: filterIndex,
        baseQuery: base,
        query: query,
      ),
      onError: (error, _) => RestaurantListState(
        status: RestaurantListStatus.failure,
        selectedFilterIndex: filterIndex,
        baseQuery: base,
        query: query,
        failure: AppException.from(error),
      ),
    );
  }
}
