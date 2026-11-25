import 'dart:async';

import 'package:cheering/core/cache/cache_key.dart';
import 'package:cheering/core/cache/cache_policy.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/cache/cache_store.dart';
import 'package:cheering/core/cache/json_codec.dart';
import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:flutter_test/flutter_test.dart';

const _codec = JsonCodec<String>(decode: _decode, encode: _encode);
String _decode(Map<String, dynamic> json) => json['v'] as String;
Map<String, dynamic> _encode(String v) => {'v': v};

const _key = CacheKey('item');
const _swr = CachePolicy.staleWhileRevalidate(ttl: Duration(hours: 1));

void main() {
  late MemoryCacheStore store;
  late DateTime now;
  late CacheService cache;

  setUp(() {
    store = MemoryCacheStore();
    now = DateTime(2026, 1, 1, 12);
    cache = CacheService(store, clock: () => now);
  });

  group('CacheKey', () {
    test('is independent of param insertion order and ignores nulls', () {
      const a = CacheKey('r', {'limit': 20, 'offset': 0, 'q': null});
      const b = CacheKey('r', {'offset': 0, 'limit': 20});
      expect(a.value, 'r?limit=20&offset=0');
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });

    test('equal maps built separately give the same key', () {
      const first = CacheKey('r', <String, Object?>{'limit': 20});
      const second = CacheKey('r', <String, Object?>{'limit': 20});
      expect(first.value, second.value);
    });
  });

  group('watch', () {
    test('cache miss fetches, stores and emits once', () async {
      var calls = 0;
      final values = await cache
          .watch(
            _key,
            policy: _swr,
            codec: _codec,
            fetch: () async {
              calls++;
              return const Success('fresh', statusCode: 200);
            },
          )
          .toList();

      expect(values, ['fresh']);
      expect(calls, 1);
      expect(cache.read(_key, codec: _codec), 'fresh');
    });

    test('stale-while-revalidate emits cache then changed data', () async {
      await cache.put(_key, 'old', policy: _swr, codec: _codec);
      final values = await cache
          .watch(
            _key,
            policy: _swr,
            codec: _codec,
            fetch: () async => const Success('new', statusCode: 200),
          )
          .toList();
      expect(values, ['old', 'new']);
    });

    test('does not emit again when fresh data equals the cache', () async {
      await cache.put(_key, 'same', policy: _swr, codec: _codec);
      final values = await cache
          .watch(
            _key,
            policy: _swr,
            codec: _codec,
            fetch: () async => const Success('same', statusCode: 200),
          )
          .toList();
      expect(values, ['same']);
    });

    test('skips the network while data is still fresh', () async {
      const policy = CachePolicy.cacheFirst(ttl: Duration(hours: 1));
      await cache.put(_key, 'cached', policy: policy, codec: _codec);
      now = now.add(const Duration(minutes: 30));

      var calls = 0;
      final values = await cache
          .watch(
            _key,
            policy: policy,
            codec: _codec,
            fetch: () async {
              calls++;
              return const Success('network', statusCode: 200);
            },
          )
          .toList();

      expect(values, ['cached']);
      expect(calls, 0);
    });

    test('expired data is never served', () async {
      await cache.put(_key, 'old', policy: _swr, codec: _codec);
      now = now.add(const Duration(hours: 2));
      final values = await cache
          .watch(
            _key,
            policy: _swr,
            codec: _codec,
            fetch: () async => const Success('new', statusCode: 200),
          )
          .toList();
      expect(values, ['new']);
    });

    test('network failure keeps cached data silently', () async {
      await cache.put(_key, 'old', policy: _swr, codec: _codec);
      final values = await cache
          .watch(
            _key,
            policy: _swr,
            codec: _codec,
            fetch: () async => const Failure<String>(NetworkException()),
          )
          .toList();
      expect(values, ['old']);
    });

    test('network failure without cache throws', () {
      expect(
        cache
            .watch(
              _key,
              policy: _swr,
              codec: _codec,
              fetch: () async => const Failure<String>(NetworkException()),
            )
            .toList(),
        throwsA(isA<NetworkException>()),
      );
    });

    test('concurrent watchers of one key share a single request', () async {
      var calls = 0;
      final gate = Completer<ApiResult<String>>();
      Future<ApiResult<String>> fetch() {
        calls++;
        return gate.future;
      }

      final a = cache
          .watch(_key, policy: _swr, codec: _codec, fetch: fetch)
          .toList();
      final b = cache
          .watch(_key, policy: _swr, codec: _codec, fetch: fetch)
          .toList();
      gate.complete(const Success('v', statusCode: 200));

      expect(await a, ['v']);
      expect(await b, ['v']);
      expect(calls, 1);
    });

    test('a response in flight during clear() is not written back', () async {
      final started = Completer<void>();
      final gate = Completer<ApiResult<String>>();
      final pending = cache
          .watch(
            _key,
            policy: _swr,
            codec: _codec,
            fetch: () {
              started.complete();
              return gate.future;
            },
          )
          .toList();

      await started.future;
      await cache.clear();
      gate.complete(const Success('previous user', statusCode: 200));
      await pending;

      expect(cache.read(_key, codec: _codec), isNull);
    });
  });

  test('evictExpired removes only expired entries', () async {
    await cache.put(
      const CacheKey('short'),
      'a',
      policy: const CachePolicy.staleWhileRevalidate(ttl: Duration(minutes: 1)),
      codec: _codec,
    );
    await cache.put(const CacheKey('long'), 'b', policy: _swr, codec: _codec);

    await store.evictExpired(now.add(const Duration(minutes: 5)));

    expect(store.get('short'), isNull);
    expect(store.get('long'), isNotNull);
  });

  test('JsonCodec.list round-trips through the {data: [...]} envelope', () {
    final list = _codec.list;
    final json = list.encode(['x', 'y']);
    expect(json, {
      'data': [
        {'v': 'x'},
        {'v': 'y'},
      ],
    });
    expect(list.decode(json), ['x', 'y']);
  });
}
