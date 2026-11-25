import 'package:meta/meta.dart';

/// Converts a value to and from the JSON map stored in the cache.
///
/// Define one codec next to each model and reuse it everywhere:
///
/// ```dart
/// static const codec = JsonCodec<CartModel>(
///   decode: CartModel.fromJson,
///   encode: _toJson,
/// );
/// ```
///
/// Use [list] for collections instead of hand-writing the `{'data': [...]}`
/// wrapper in every repository.
@immutable
final class JsonCodec<T> {
  const JsonCodec({required this.decode, required this.encode});

  final T Function(Map<String, dynamic> json) decode;
  final Map<String, dynamic> Function(T value) encode;

  /// A codec for `List<T>`, stored as `{'data': [...]}`.
  JsonCodec<List<T>> get list => JsonCodec<List<T>>(
    decode: (json) => [
      for (final item in json['data'] as List<dynamic>? ?? const [])
        decode(item as Map<String, dynamic>),
    ],
    encode: (items) => {
      'data': [for (final item in items) encode(item)],
    },
  );
}
