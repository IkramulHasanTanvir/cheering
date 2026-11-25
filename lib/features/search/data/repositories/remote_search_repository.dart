import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/features/search/data/sources/search_remote_source.dart';
import 'package:cheering/features/search/domain/entities/search_filters.dart';
import 'package:cheering/features/search/domain/entities/search_result.dart';
import 'package:cheering/features/search/domain/repositories/search_repository.dart';
import 'package:cheering/shared/location/delivery_location.dart';

final class RemoteSearchRepository implements SearchRepository {
  const RemoteSearchRepository(this._source, this._location);

  final SearchRemoteSource _source;
  final DeliveryLocation _location;

  @override
  Future<SearchResult> search(
    String query, {
    SearchSort sort = SearchSort.relevance,
  }) async => (await _source.search(
    query,
    sort: sort,
    at: _location.point,
  )).getOrThrow();
}
