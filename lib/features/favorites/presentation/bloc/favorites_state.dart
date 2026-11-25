import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/food/food.dart';

enum FavoritesStatus { initial, loading, success, failure }

@immutable
final class FavoritesState extends Equatable {
  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.favorites = const [],
    this.favoriteIds = const {},
    this.loadFailure,
    this.toggleFailure,
  });

  final FavoritesStatus status;
  final List<Restaurant> favorites;

  /// Also holds restaurants favorited from screens where the full list was
  /// never loaded, so hearts stay correct everywhere.
  final Set<String> favoriteIds;

  /// Why the list could not be loaded (only when there is nothing to show).
  final AppException? loadFailure;

  /// The last toggle that failed and was rolled back. Shown once as a toast.
  final AppException? toggleFailure;

  bool get isLoading =>
      status == FavoritesStatus.initial || status == FavoritesStatus.loading;

  /// Whether [restaurantId] is a favorite. Before anything is known about the
  /// user's favorites, [fallback] (usually the API's own flag) is used.
  bool isFavorite(String restaurantId, {bool fallback = false}) =>
      status == FavoritesStatus.success || favoriteIds.isNotEmpty
      ? favoriteIds.contains(restaurantId)
      : fallback;

  /// Returns a copy with [restaurant] added to or removed from the favorites.
  FavoritesState withFavorite(Restaurant restaurant, {required bool on}) {
    final id = restaurant.id;
    final others = [
      for (final r in favorites)
        if (r.id != id) r,
    ];
    return copyWith(
      favoriteIds: on ? {...favoriteIds, id} : ({...favoriteIds}..remove(id)),
      favorites: on
          ? [restaurant.copyWith(isFavorite: true), ...others]
          : others,
    );
  }

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<Restaurant>? favorites,
    Set<String>? favoriteIds,
    AppException? loadFailure,
    AppException? toggleFailure,
  }) => FavoritesState(
    status: status ?? this.status,
    favorites: favorites ?? this.favorites,
    favoriteIds: favoriteIds ?? this.favoriteIds,
    loadFailure: loadFailure ?? this.loadFailure,
    toggleFailure: toggleFailure ?? this.toggleFailure,
  );

  @override
  List<Object?> get props => [
    status,
    favorites,
    favoriteIds,
    loadFailure,
    toggleFailure,
  ];
}
