import 'dart:async';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:cheering/features/favorites/favorites.dart';
import 'package:cheering/features/food/food.dart';
import 'package:flutter_test/flutter_test.dart';

Restaurant _restaurant(String id, {bool isFavorite = false}) => Restaurant.stub(
  id: id,
  name: 'R$id',
  minOrderAmount: 0,
  isOpen: true,
).copyWith(isFavorite: isFavorite);

final class _FakeRepository implements FavoritesRepository {
  List<Restaurant> favorites = const [];
  Object? toggleError;
  Completer<void>? toggleGate;
  final Set<String> serverIds = {};
  int toggleCalls = 0;

  @override
  Stream<List<Restaurant>> watchFavorites() async* {
    yield favorites;
  }

  @override
  Future<bool> toggle(String restaurantId) async {
    toggleCalls++;
    await toggleGate?.future;
    if (toggleError != null) throw toggleError!;
    return serverIds.remove(restaurantId) ? false : serverIds.add(restaurantId);
  }
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late _FakeRepository repository;
  late FavoritesBloc bloc;

  setUp(() {
    repository = _FakeRepository();
    bloc = FavoritesBloc(repository);
  });

  tearDown(() => bloc.close());

  test('loads favorites and indexes their ids', () async {
    repository.favorites = [_restaurant('1'), _restaurant('2')];

    bloc.add(const FavoritesRequested());
    await _settle();

    expect(bloc.state.status, FavoritesStatus.success);
    expect(bloc.state.favorites.map((r) => r.id), ['1', '2']);
    expect(bloc.state.isFavorite('2'), isTrue);
    expect(bloc.state.isFavorite('3'), isFalse);
  });

  test('toggle is optimistic and confirmed by the server', () async {
    repository.toggleGate = Completer<void>();
    final restaurant = _restaurant('7');

    bloc.add(FavoriteToggled(restaurant));
    await _settle();
    expect(bloc.state.isFavorite('7'), isTrue, reason: 'flipped before reply');

    repository.toggleGate!.complete();
    await _settle();
    expect(bloc.state.isFavorite('7'), isTrue);
    expect(bloc.state.favorites.single.isFavorite, isTrue);
  });

  test('failed toggle rolls back and reports the error', () async {
    repository.toggleError = const NetworkException();

    bloc.add(FavoriteToggled(_restaurant('7')));
    await _settle();

    expect(bloc.state.isFavorite('7'), isFalse);
    expect(bloc.state.favorites, isEmpty);
    expect(bloc.state.toggleFailure, isA<NetworkException>());
  });

  test('rapid double tap runs toggles one after another', () async {
    final restaurant = _restaurant('7');

    bloc
      ..add(FavoriteToggled(restaurant))
      ..add(FavoriteToggled(restaurant));
    await _settle();
    await _settle();

    expect(repository.toggleCalls, 2);
    expect(bloc.state.isFavorite('7'), isFalse);
    expect(repository.serverIds, isEmpty);
  });

  test('falls back to the API flag before favorites are known', () {
    expect(bloc.state.isFavorite('9', fallback: true), isTrue);
  });

  test('cleared resets everything for the next user', () async {
    repository.favorites = [_restaurant('1')];
    bloc.add(const FavoritesRequested());
    await _settle();

    bloc.add(const FavoritesCleared());
    await _settle();

    expect(bloc.state, const FavoritesState());
  });
}
