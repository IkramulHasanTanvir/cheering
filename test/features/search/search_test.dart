import 'dart:io';

import 'package:cheering/core/storage/app_preferences.dart';
import 'package:cheering/features/search/domain/entities/search_filters.dart';
import 'package:cheering/features/search/domain/entities/search_result.dart';
import 'package:cheering/features/search/domain/repositories/search_repository.dart';
import 'package:cheering/features/search/presentation/bloc/search_bloc.dart';
import 'package:cheering/features/search/presentation/bloc/search_event.dart';
import 'package:cheering/features/search/presentation/bloc/search_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

final class _FakeSearch implements SearchRepository {
  final List<String> queries = [];

  @override
  Future<SearchResult> search(
    String query, {
    SearchSort sort = SearchSort.relevance,
  }) async {
    queries.add(query);
    return const SearchResult(restaurants: [], items: [], categories: []);
  }
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('SearchBloc', () {
    late Directory dir;
    late _FakeSearch search;
    late SearchBloc bloc;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('search_test');
      Hive.init(dir.path);
      search = _FakeSearch();
      bloc = SearchBloc(search, await AppPreferences.open());
    });

    tearDown(() async {
      await bloc.close();
      await Hive.close();
      await dir.delete(recursive: true);
    });

    test('fast typing sends one search for the final text', () async {
      for (final text in ['p', 'pi', 'piz', 'pizza']) {
        bloc.add(SearchTyped(text));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));

      expect(search.queries, ['pizza']);
      expect(bloc.state.status, SearchStatus.success);
      expect(bloc.state.recentSearches.first, 'pizza');
    });

    test('clearing cancels a pending search', () async {
      bloc
        ..add(const SearchTyped('burger'))
        ..add(const SearchCleared());
      await Future<void>.delayed(const Duration(milliseconds: 500));

      expect(search.queries, isEmpty);
      expect(bloc.state.isIdle, isTrue);
    });

    test('a submitted search runs immediately', () async {
      bloc.add(const SearchSubmitted('biryani'));
      await _settle();
      await _settle();

      expect(search.queries, ['biryani']);
    });
  });
}
