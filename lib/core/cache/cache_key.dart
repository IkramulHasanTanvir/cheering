import 'package:meta/meta.dart';

/// Identifies one cached resource.
///
/// The string [value] is deterministic: the same [namespace] and the same
/// [params] (in any insertion order) always produce the same key. Entries
/// whose value is `null` are ignored.
///
/// ```dart
/// const CacheKey('restaurants', {'offset': 0, 'limit': 20}).value
/// // => 'restaurants?limit=20&offset=0'
/// ```
@immutable
final class CacheKey {
  const CacheKey(this.namespace, [this.params = const {}]);

  final String namespace;
  final Map<String, Object?> params;

  String get value {
    final entries = params.entries.where((e) => e.value != null).toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    if (entries.isEmpty) return namespace;
    final query = entries.map((e) => '${e.key}=${e.value}').join('&');
    return '$namespace?$query';
  }

  @override
  bool operator ==(Object other) => other is CacheKey && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'CacheKey($value)';
}
