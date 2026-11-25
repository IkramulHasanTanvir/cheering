import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/search/domain/entities/search_filters.dart';
import 'package:cheering/features/search/domain/entities/search_result.dart';

enum SearchStatus { initial, loading, success, failure }

@immutable
final class SearchState extends Equatable {
  const SearchState({
    this.status = SearchStatus.initial,
    this.result,
    this.failure,
    this.query = '',
    this.recentSearches = const [],
    this.filters = const SearchFilterSelection(),
  });

  final SearchStatus status;
  final SearchResult? result;
  final AppException? failure;
  final String query;
  final List<String> recentSearches;
  final SearchFilterSelection filters;

  bool get isIdle => query.trim().isEmpty;

  SearchState copyWith({
    SearchStatus? status,
    SearchResult? result,
    AppException? failure,
    String? query,
    List<String>? recentSearches,
    SearchFilterSelection? filters,
  }) => SearchState(
    status: status ?? this.status,
    result: result ?? this.result,
    failure: failure ?? this.failure,
    query: query ?? this.query,
    recentSearches: recentSearches ?? this.recentSearches,
    filters: filters ?? this.filters,
  );

  /// Back to the idle screen, keeping recent searches and filters.
  SearchState cleared() =>
      SearchState(recentSearches: recentSearches, filters: filters);

  @override
  List<Object?> get props => [
    status,
    result,
    failure,
    query,
    recentSearches,
    filters,
  ];
}
