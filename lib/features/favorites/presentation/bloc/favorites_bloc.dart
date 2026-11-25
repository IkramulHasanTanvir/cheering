import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:cheering/features/favorites/presentation/bloc/favorites_event.dart';
import 'package:cheering/features/favorites/presentation/bloc/favorites_state.dart';
import 'package:cheering/features/food/food.dart';

/// App-wide favorites state, shared by the favorites page and every heart
/// button.
final class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc(this._repository) : super(const FavoritesState()) {
    on<FavoritesRequested>(_onRequested, transformer: restartable());
    // Sequential: a second tap waits for the first, so rollbacks never mix.
    on<FavoriteToggled>(_onToggled, transformer: sequential());
    on<FavoritesCleared>(_onCleared);
  }

  final FavoritesRepository _repository;

  Future<void> _onRequested(
    FavoritesRequested event,
    Emitter<FavoritesState> emit,
  ) async {
    // Keep showing what we have while refreshing.
    if (state.favorites.isEmpty) {
      emit(state.copyWith(status: FavoritesStatus.loading));
    }

    await emit.forEach<List<Restaurant>>(
      _repository.watchFavorites(),
      onData: (favorites) => FavoritesState(
        status: FavoritesStatus.success,
        favorites: favorites,
        favoriteIds: {for (final r in favorites) r.id},
        toggleFailure: state.toggleFailure,
      ),
      onError: (error, _) => state.copyWith(
        status: state.favorites.isEmpty ? FavoritesStatus.failure : null,
        loadFailure: AppException.from(error),
      ),
    );
  }

  Future<void> _onToggled(
    FavoriteToggled event,
    Emitter<FavoritesState> emit,
  ) async {
    final restaurant = event.restaurant;
    final before = state;
    final wasFavorite = before.isFavorite(
      restaurant.id,
      fallback: restaurant.isFavorite,
    );

    // Optimistic: flip immediately, confirm or roll back when the server answers.
    emit(before.withFavorite(restaurant, on: !wasFavorite));

    try {
      final isFavorite = await _repository.toggle(restaurant.id);
      if (isFavorite == wasFavorite) {
        emit(state.withFavorite(restaurant, on: isFavorite));
      }
    } catch (error) {
      emit(before.copyWith(toggleFailure: AppException.from(error)));
    }
  }

  void _onCleared(FavoritesCleared event, Emitter<FavoritesState> emit) =>
      emit(const FavoritesState());
}
