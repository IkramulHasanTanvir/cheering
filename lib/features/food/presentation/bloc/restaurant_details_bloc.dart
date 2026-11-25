import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/domain/repositories/food_repository.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_details_event.dart';
import 'package:cheering/features/food/presentation/bloc/restaurant_details_state.dart';

/// A restaurant's header and menu. The menu comes from cache first, so a
/// revisit shows instantly; restaurant details always come from the server.
final class RestaurantDetailsBloc
    extends Bloc<RestaurantDetailsEvent, RestaurantDetailsState> {
  RestaurantDetailsBloc(this._food) : super(const RestaurantDetailsState()) {
    on<RestaurantDetailsRequested>(_onRequested, transformer: restartable());
  }

  final FoodRepository _food;

  Future<void> _onRequested(
    RestaurantDetailsRequested event,
    Emitter<RestaurantDetailsState> emit,
  ) async {
    final id = event.restaurant?.id ?? event.id!;
    emit(
      state.copyWith(
        status: RestaurantDetailsStatus.loading,
        restaurant: event.restaurant,
      ),
    );

    var menuLoaded = false;
    // Ready once both the header and a menu are known.
    RestaurantDetailsStatus settled() => menuLoaded && state.restaurant != null
        ? RestaurantDetailsStatus.success
        : state.status;

    Future<void> loadRestaurant() async {
      try {
        final restaurant = await _food.restaurant(id);
        emit(state.copyWith(restaurant: restaurant));
        emit(state.copyWith(status: settled()));
      } catch (error) {
        if (state.restaurant == null) {
          emit(
            state.copyWith(
              status: RestaurantDetailsStatus.failure,
              failure: AppException.from(error),
            ),
          );
        }
      }
    }

    Future<void> loadMenu() => emit.forEach<List<MenuCategory>>(
      _food.watchMenu(id),
      onData: (menu) {
        menuLoaded = true;
        return state
            .copyWith(menuCategories: menu)
            .copyWith(
              status: menuLoaded && state.restaurant != null
                  ? RestaurantDetailsStatus.success
                  : state.status,
            );
      },
      onError: (error, _) => state.copyWith(
        status: RestaurantDetailsStatus.failure,
        failure: AppException.from(error),
      ),
    );

    await Future.wait([loadRestaurant(), loadMenu()]);
  }
}
