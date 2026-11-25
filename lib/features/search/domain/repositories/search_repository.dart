import 'package:cheering/features/search/domain/entities/search_filters.dart';
import 'package:cheering/features/search/domain/entities/search_result.dart';

/// Restaurant, dish and category search, around the delivery location.
abstract interface class SearchRepository {
  Future<SearchResult> search(String query, {SearchSort sort});
}
