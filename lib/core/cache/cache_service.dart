import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/cache/cache_entry.dart';
import 'package:cheering/core/cache/cache_key.dart';
import 'package:cheering/core/cache/cache_policy.dart';
import 'package:cheering/core/cache/cache_store.dart';
import 'package:cheering/core/cache/json_codec.dart';

/// The app's single data cache.
///
/// Repositories describe *what* to cache ([CacheKey], [CachePolicy],
/// [JsonCodec]) and *how* to fetch it. This class decides when to hit the
/// network, deduplicates identical requests and skips emissions that would
/// not change anything.
final class CacheService {
  CacheService(this._store, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  /// Payloads larger than this are JSON-decoded off the UI thread.
  static const int _isolateDecodeThreshold = 64 * 1024;

  final CacheStore _store;
  final DateTime Function() _now;
  final Map<String, Future<Object?>> _inFlight = {};

  /// Incremented by [clear] so responses that were already in flight for the
  /// previous session are not written back into the cache.
  int _generation = 0;

  /// Emits the cached value (if any), then the fetched value when the policy
  /// asks for a refresh and the data actually changed.
  ///
  /// Throws the fetch error only when there is no cached value to fall back on.
  Stream<T> watch<T>(
    CacheKey key, {
    required CachePolicy policy,
    required JsonCodec<T> codec,
    required Future<ApiResult<T>> Function() fetch,
  }) async* {
    if (!policy.storesData) {
      yield (await _dedupe(key, fetch)).getOrThrow();
      return;
    }

    final now = _now();
    final entry = _store.get(key.value);
    final cached = await _decode(key, entry, codec, now);

    if (cached != null) {
      yield cached;
      if (entry!.ageAt(now) < policy.refreshAfter) return;
    }

    final generation = _generation;
    switch (await _dedupe(key, fetch)) {
      case Success(:final data):
        if (generation == _generation) {
          // The cache is best effort: failing to store must never hide fresh
          // data from the user.
          try {
            await put(key, data, policy: policy, codec: codec);
          } catch (e) {
            debugPrint('[CacheService] could not store ${key.value}: $e');
          }
        }
        if (!_same(data, cached)) yield data;
      case Failure(:final exception):
        if (cached == null) throw exception;
    }
  }

  /// Returns the cached value, or `null` when missing, expired or unreadable.
  T? read<T>(CacheKey key, {required JsonCodec<T> codec}) {
    final entry = _store.get(key.value);
    final now = _now();
    if (entry == null || entry.isExpiredAt(now)) return null;
    return _decodeJson(key, codec, _parse(entry.bytes));
  }

  /// Writes [value] (for example the server response to a mutation) so the
  /// next read is instant instead of a cache miss.
  Future<void> put<T>(
    CacheKey key,
    T value, {
    required CachePolicy policy,
    required JsonCodec<T> codec,
  }) {
    if (!policy.storesData) return Future.value();
    final now = _now();
    return _store.put(
      key.value,
      CacheEntry(
        bytes: utf8.encode(jsonEncode(codec.encode(value))),
        storedAt: now,
        expiresAt: now.add(policy.ttl),
      ),
    );
  }

  Future<void> evict(CacheKey key) => _store.evict(key.value);

  /// Removes everything. Call when the signed-in user changes.
  Future<void> clear() {
    _generation++;
    return _store.clear();
  }

  // ── Legacy API ─────────────────────────────────────────────────────────────
  // Kept so features can migrate one at a time. Remove once unused.

  @Deprecated('Use watch() with a JsonCodec and an AppCachePolicies entry.')
  Stream<T> getOrFetch<T>(
    CacheKey key, {
    required T Function(Map<String, dynamic> json) fromJson,
    required Map<String, dynamic> Function(T data) toJson,
    required Future<ApiResult<T>> Function() fetch,
    Duration ttl = const Duration(minutes: 30),
  }) => watch(
    key,
    policy: CachePolicy.staleWhileRevalidate(ttl: ttl),
    codec: JsonCodec(decode: fromJson, encode: toJson),
    fetch: fetch,
  );

  @Deprecated('Use read() with a JsonCodec.')
  T? get<T>(
    CacheKey key, {
    required T Function(Map<String, dynamic> json) fromJson,
  }) => read(
    key,
    codec: JsonCodec(decode: fromJson, encode: (_) => const {}),
  );

  @Deprecated('Use put() with a JsonCodec and an AppCachePolicies entry.')
  Future<void> set<T>(
    CacheKey key,
    T data, {
    required Map<String, dynamic> Function(T data) toJson,
    Duration ttl = const Duration(minutes: 30),
  }) => put(
    key,
    data,
    policy: CachePolicy.staleWhileRevalidate(ttl: ttl),
    codec: JsonCodec(decode: (_) => throw UnsupportedError(''), encode: toJson),
  );

  @Deprecated('Use evict().')
  Future<void> remove(CacheKey key) => evict(key);

  // ── Internals ──────────────────────────────────────────────────────────────

  Future<ApiResult<T>> _dedupe<T>(
    CacheKey key,
    Future<ApiResult<T>> Function() fetch,
  ) {
    final pending = _inFlight[key.value];
    if (pending != null) return pending as Future<ApiResult<T>>;

    // Block body on purpose: returning the removed future from the callback
    // would make `whenComplete` wait on itself.
    final future = fetch().whenComplete(() {
      _inFlight.remove(key.value);
    });
    _inFlight[key.value] = future;
    return future;
  }

  Future<T?> _decode<T>(
    CacheKey key,
    CacheEntry? entry,
    JsonCodec<T> codec,
    DateTime now,
  ) async {
    if (entry == null || entry.isExpiredAt(now)) return null;
    final bytes = entry.bytes;
    final json = bytes.length > _isolateDecodeThreshold
        ? await Isolate.run(() => _parse(bytes))
        : _parse(bytes);
    return _decodeJson(key, codec, json);
  }

  T? _decodeJson<T>(
    CacheKey key,
    JsonCodec<T> codec,
    Map<String, dynamic>? json,
  ) {
    if (json != null) {
      try {
        return codec.decode(json);
      } catch (e) {
        debugPrint('[CacheService] dropping unreadable ${key.value}: $e');
      }
    }
    evict(key);
    return null;
  }

  static Map<String, dynamic>? _parse(Uint8List bytes) {
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      return decoded is Map ? Map<String, dynamic>.from(decoded) : null;
    } catch (_) {
      return null;
    }
  }

  static bool _same(Object? a, Object? b) =>
      a is List && b is List ? listEquals(a, b) : a == b;
}
