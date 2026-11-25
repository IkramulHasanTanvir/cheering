import 'package:flutter_test/flutter_test.dart';
import 'package:cheering/features/food/domain/entities/reel.dart';
import 'package:cheering/features/food/domain/entities/reels_query.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';
import 'package:cheering/features/food/domain/repositories/food_repository.dart';
import 'package:cheering/features/food/presentation/bloc/reels_bloc.dart';
import 'package:cheering/features/food/presentation/bloc/reels_event.dart';
import 'package:cheering/features/food/presentation/bloc/reels_state.dart';

class FakeFoodRepository implements FoodRepository {
  FakeFoodRepository(this.responses);
  final List<ReelsPage> responses;

  @override
  Stream<ReelsPage> watchReels(ReelsQuery query) {
    return Stream.fromIterable(responses);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const dummyRestaurant = Restaurant(
    id: '1',
    name: 'Test Rest',
    slug: 'test-rest',
    cuisineTypes: ['Burger'],
    ratingAvg: 4.5,
    ratingCount: 10,
    avgPrepTimeMins: 20,
    deliveryFee: 15,
    minOrderAmount: 50,
    isOpen: true,
    isFavorite: false,
  );

  final dummyReel = Reel(
    id: 'r1',
    videoUrl: 'https://example.com/video.mp4',
    durationSeconds: 15,
    restaurant: dummyRestaurant,
    createdAt: DateTime.now(),
  );

  const dummyMeta = ReelsPageInfo(
    total: 1,
    limit: 20,
    offset: 0,
    page: 1,
    hasMore: false,
  );

  test('ReelsBloc loads reels and updates state to success', () async {
    final fakeRepo = FakeFoodRepository([
      ReelsPage(reels: [dummyReel], meta: dummyMeta),
    ]);
    final bloc = ReelsBloc(fakeRepo);

    expect(bloc.state.status, ReelsStatus.initial);

    bloc.add(const ReelsRequested());

    await expectLater(
      bloc.stream,
      emitsInOrder([
        predicate<ReelsState>((s) => s.status == ReelsStatus.loading),
        predicate<ReelsState>(
          (s) => s.status == ReelsStatus.success && s.reels.length == 1,
        ),
      ]),
    );

    await bloc.close();
  });
}
