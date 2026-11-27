import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/storage/app_preferences.dart';
import 'package:cheering/features/search/domain/repositories/search_repository.dart';
import 'package:cheering/features/search/presentation/bloc/search_event.dart';
import 'package:cheering/features/search/presentation/bloc/search_state.dart';

final class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc(this._search, this._preferences) : super(const SearchState()) {
    on<RecentSearchesRequested>(
      (event, emit) =>
          emit(state.copyWith(recentSearches: _preferences.recentSearches)),
    );
    on<RecentSearchesCleared>((event, emit) async {
      await _preferences.clearRecentSearches();
      emit(state.copyWith(recentSearches: const []));
    }, transformer: droppable());
    on<SearchQueryEvent>(
      _onQueryEvent,
      transformer: _latestWithDebouncedTyping,
    );
  }

  static const _typingPause = Duration(milliseconds: 400);

  final SearchRepository _search;
  final AppPreferences _preferences;

  /// Like `restartable()`, but [SearchTyped] waits for a pause in typing.
  static Stream<SearchQueryEvent> _latestWithDebouncedTyping(
    Stream<SearchQueryEvent> events,
    EventMapper<SearchQueryEvent> mapper,
  ) => events.switchMap(
    (event) => event is SearchTyped
        ? Rx.timer(event, _typingPause).switchMap(mapper)
        : mapper(event),
  );

  Future<void> _onQueryEvent(
    SearchQueryEvent event,
    Emitter<SearchState> emit,
  ) async {
    final query = switch (event) {
      SearchTyped(:final query) ||
      SearchSubmitted(:final query) => query.trim(),
      SearchCleared() => '',
      SearchFiltersApplied() => state.query,
    };
    final filters = event is SearchFiltersApplied ? event.filters : null;

    if (query.isEmpty) {
      emit(state.cleared().copyWith(filters: filters));
      return;
    }

    emit(
      state.copyWith(
        query: query,
        filters: filters,
        status: SearchStatus.loading,
      ),
    );
    try {
      final result = await _search.search(query, sort: state.filters.sort);
      await _preferences.addRecentSearch(query);
      emit(
        state.copyWith(
          status: SearchStatus.success,
          result: result,
          recentSearches: _preferences.recentSearches,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: SearchStatus.failure,
          failure: AppException.from(error),
        ),
      );
    }
  }
}
