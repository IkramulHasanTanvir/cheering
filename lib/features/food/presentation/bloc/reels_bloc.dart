import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/food/domain/entities/reel.dart';
import 'package:cheering/features/food/domain/repositories/food_repository.dart';
import 'package:cheering/features/food/presentation/bloc/reels_event.dart';
import 'package:cheering/features/food/presentation/bloc/reels_state.dart';

final class ReelsBloc extends Bloc<ReelsEvent, ReelsState> {
  ReelsBloc(this._food) : super(const ReelsState()) {
    on<ReelsRequested>(_onRequested, transformer: restartable());
    on<MoreReelsRequested>(_onMoreRequested, transformer: droppable());
  }

  final FoodRepository _food;

  Future<void> _onRequested(
    ReelsRequested event,
    Emitter<ReelsState> emit,
  ) async {
    final query = (event.query ?? state.query).copyWith(offset: 0);
    emit(
      state.copyWith(
        status: state.reels.isEmpty ? ReelsStatus.loading : state.status,
        query: query,
      ),
    );

    await emit.forEach<ReelsPage>(
      _food.watchReels(query),
      onData: (page) => state.copyWith(
        status: ReelsStatus.success,
        reels: page.reels,
        meta: page.meta,
      ),
      onError: (error, _) => state.copyWith(
        status: state.reels.isEmpty ? ReelsStatus.failure : state.status,
        failure: AppException.from(error),
      ),
    );
  }

  Future<void> _onMoreRequested(
    MoreReelsRequested event,
    Emitter<ReelsState> emit,
  ) async {
    if (!state.hasMore) return;
    emit(state.copyWith(isLoadingMore: true));
    try {
      final page = await _food
          .watchReels(state.query.copyWith(offset: state.reels.length))
          .first;
      final known = {for (final r in state.reels) r.id};
      emit(
        state.copyWith(
          reels: [
            ...state.reels,
            for (final r in page.reels)
              if (!known.contains(r.id)) r,
          ],
          meta: page.meta,
          isLoadingMore: false,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(isLoadingMore: false, failure: AppException.from(error)),
      );
    }
  }
}
