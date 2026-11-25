import 'dart:typed_data';

import 'package:hive/hive.dart';
import 'package:meta/meta.dart';

/// A single cached payload together with the timestamps the cache policy
/// needs to decide whether it is still usable or should be refreshed.
@immutable
final class CacheEntry {
  const CacheEntry({
    required this.bytes,
    required this.storedAt,
    required this.expiresAt,
  });

  /// UTF-8 encoded JSON.
  final Uint8List bytes;

  /// When the entry was written. Used to decide whether data is fresh.
  final DateTime storedAt;

  /// After this moment the entry is never served, not even as a fallback.
  final DateTime expiresAt;

  bool isExpiredAt(DateTime now) => now.isAfter(expiresAt);

  Duration ageAt(DateTime now) => now.difference(storedAt);
}

/// Hive serializer for [CacheEntry].
///
/// When the binary layout changes, bump [typeId] *and*
/// `HiveCacheStore.boxName` so old data is dropped instead of misread.
final class CacheEntryAdapter extends TypeAdapter<CacheEntry> {
  @override
  final int typeId = 1;

  @override
  CacheEntry read(BinaryReader reader) => CacheEntry(
    bytes: reader.readByteList(),
    storedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    expiresAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
  );

  @override
  void write(BinaryWriter writer, CacheEntry obj) {
    writer
      ..writeByteList(obj.bytes)
      ..writeInt(obj.storedAt.millisecondsSinceEpoch)
      ..writeInt(obj.expiresAt.millisecondsSinceEpoch);
  }
}
