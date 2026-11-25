import 'package:cheering/features/search/domain/entities/search_filters.dart';

sealed class SearchEvent {
  const SearchEvent();
}

final class RecentSearchesRequested extends SearchEvent {
  const RecentSearchesRequested();
}

final class RecentSearchesCleared extends SearchEvent {
  const RecentSearchesCleared();
}

/// Anything that changes which results are shown. Only the newest one runs:
/// a new event cancels a pending or running search.
sealed class SearchQueryEvent extends SearchEvent {
  const SearchQueryEvent();
}

/// The user is typing. Searches after a short pause.
final class SearchTyped extends SearchQueryEvent {
  const SearchTyped(this.query);

  final String query;
}

/// Search right away (keyboard action or a recent search was tapped).
final class SearchSubmitted extends SearchQueryEvent {
  const SearchSubmitted(this.query);

  final String query;
}

/// The search field was emptied.
final class SearchCleared extends SearchQueryEvent {
  const SearchCleared();
}

final class SearchFiltersApplied extends SearchQueryEvent {
  const SearchFiltersApplied(this.filters);

  final SearchFilterSelection filters;
}
