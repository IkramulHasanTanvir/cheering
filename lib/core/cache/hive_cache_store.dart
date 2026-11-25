import 'package:hive_flutter/hive_flutter.dart';

import 'package:cheering/core/cache/cache_entry.dart';
import 'package:cheering/core/cache/cache_store.dart';

/// [CacheStore] persisted on disk with Hive.
///
/// Keys are deterministic (see `CacheKey`) and expired entries are purged on
/// every [open], so the box stays bounded.
final class HiveCacheStore implements CacheStore {
  HiveCacheStore._(this._box);

  /// Bump together with [CacheEntryAdapter.typeId] when the format changes.
  static const String boxName = 'app_cache_v2';

  /// Boxes written by older app versions. Deleted on [open].
  static const List<String> _legacyBoxNames = ['app_cache'];

  final Box<CacheEntry> _box;

  /// Opens the box, drops legacy data and evicts expired entries.
  ///
  /// `Hive.initFlutter()` must have been called first.
  static Future<HiveCacheStore> open() async {
    if (!Hive.isAdapterRegistered(CacheEntryAdapter().typeId)) {
      Hive.registerAdapter(CacheEntryAdapter());
    }
    for (final legacy in _legacyBoxNames) {
      await Hive.deleteBoxFromDisk(legacy);
    }

    final store = HiveCacheStore._(await Hive.openBox<CacheEntry>(boxName));
    await store.evictExpired(DateTime.now());
    return store;
  }

  @override
  CacheEntry? get(String key) => _box.get(key);

  @override
  Future<void> put(String key, CacheEntry entry) => _box.put(key, entry);

  @override
  Future<void> evict(String key) => _box.delete(key);

  @override
  Future<void> clear() => _box.clear();

  @override
  Future<void> evictExpired(DateTime now) {
    final expired = [
      for (final key in _box.keys)
        if (_box.get(key)?.isExpiredAt(now) ?? true) key,
    ];
    return _box.deleteAll(expired);
  }
}
