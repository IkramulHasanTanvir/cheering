import 'package:cheering/core/cache/cache_entry.dart';

/// Raw key/value storage behind [CacheService].
///
/// Kept deliberately small so it can be backed by Hive in the app and by a
/// plain map in tests.
abstract interface class CacheStore {
  CacheEntry? get(String key);

  Future<void> put(String key, CacheEntry entry);

  Future<void> evict(String key);

  Future<void> clear();

  /// Removes every entry that has expired at [now].
  Future<void> evictExpired(DateTime now);
}

/// In-memory [CacheStore], for tests and for code that must not hit disk.
final class MemoryCacheStore implements CacheStore {
  final Map<String, CacheEntry> _entries = {};

  @override
  CacheEntry? get(String key) => _entries[key];

  @override
  Future<void> put(String key, CacheEntry entry) async => _entries[key] = entry;

  @override
  Future<void> evict(String key) async => _entries.remove(key);

  @override
  Future<void> clear() async => _entries.clear();

  @override
  Future<void> evictExpired(DateTime now) async =>
      _entries.removeWhere((_, entry) => entry.isExpiredAt(now));
}
