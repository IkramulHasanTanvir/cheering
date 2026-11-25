import 'package:cheering/features/food/food.dart';

sealed class FavoritesEvent {
  const FavoritesEvent();
}

/// The favorites list should be (re)loaded, e.g. on open or pull-to-refresh.
final class FavoritesRequested extends FavoritesEvent {
  const FavoritesRequested();
}

/// The user tapped the heart on [restaurant].
final class FavoriteToggled extends FavoritesEvent {
  const FavoriteToggled(this.restaurant);

  final Restaurant restaurant;
}

/// The session ended; forget the previous user's favorites.
final class FavoritesCleared extends FavoritesEvent {
  const FavoritesCleared();
}
