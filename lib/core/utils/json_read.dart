/// Lenient, typed reads from decoded JSON.
///
/// Missing keys and unexpected types fall back to a default instead of
/// throwing, so one odd field from the server cannot break a whole screen.
///
/// ```dart
/// final price = json.number('unit_price');
/// final lines = json.list('items', CartCodecs.line.decode);
/// ```
extension JsonRead on Map<String, dynamic> {
  String string(String key, [String fallback = '']) =>
      stringOrNull(key) ?? fallback;

  String? stringOrNull(String key) => switch (this[key]) {
    null => null,
    final String value => value,
    final Object value => value.toString(),
  };

  double number(String key, [double fallback = 0]) =>
      numberOrNull(key) ?? fallback;

  double? numberOrNull(String key) => switch (this[key]) {
    final num value => value.toDouble(),
    final String value => double.tryParse(value),
    _ => null,
  };

  int integer(String key, [int fallback = 0]) =>
      numberOrNull(key)?.toInt() ?? fallback;

  bool flag(String key, [bool fallback = false]) => switch (this[key]) {
    final bool value => value,
    _ => fallback,
  };

  DateTime? date(String key) => switch (this[key]) {
    final String value => DateTime.tryParse(value),
    _ => null,
  };

  Map<String, dynamic>? object(String key) => switch (this[key]) {
    final Map<String, dynamic> value => value,
    _ => null,
  };

  List<T> list<T>(String key, T Function(Map<String, dynamic>) decode) => [
    for (final item in _items(key))
      if (item is Map<String, dynamic>) decode(item),
  ];

  List<String> strings(String key) => [
    for (final item in _items(key))
      if (item != null) item.toString(),
  ];

  List<dynamic> _items(String key) => switch (this[key]) {
    final List<dynamic> value => value,
    _ => const [],
  };
}
