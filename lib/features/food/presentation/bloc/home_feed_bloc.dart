import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/food/domain/repositories/food_repository.dart';
import 'package:cheering/features/food/presentation/bloc/home_feed_event.dart';
import 'package:cheering/features/food/presentation/bloc/home_feed_state.dart';

/// The food tab: feed sections plus the full category list.
final class HomeFeedBloc extends Bloc<HomeFeedEvent, HomeFeedState> {
  HomeFeedBloc(this._food) : super(const HomeFeedState()) {
    on<HomeFeedRequested>(_onRequested, transformer: restartable());
  }

  final FoodRepository _food;

  Future<void> _onRequested(
    HomeFeedRequested event,
    Emitter<HomeFeedState> emit,
  ) async {
    emit(
      HomeFeedState(
        status: state.feed == null ? HomeFeedStatus.loading : state.status,
        feed: state.feed,
        allCategories: state.allCategories,
      ),
    );

    await emit.forEach(
      Rx.combineLatest2(
        _food.watchHomeFeed(),
        _food.watchCategories(),
        (feed, categories) => (feed, categories),
      ),
      onData: (data) => HomeFeedState(
        status: HomeFeedStatus.success,
        feed: data.$1,
        allCategories: data.$2,
      ),
      onError: (error, _) => HomeFeedState(
        status: HomeFeedStatus.failure,
        feed: state.feed,
        allCategories: state.allCategories,
        failure: AppException.from(error),
      ),
    );
  }
}
