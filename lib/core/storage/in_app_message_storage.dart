import 'package:hive_flutter/hive_flutter.dart';

/// Remembers when each in-app message was last shown (message id → ISO time).
class InAppMessageStorage {
  InAppMessageStorage._();

  static const String _boxName = 'in_app_messages';

  static Box<String>? _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  static DateTime? lastShown(String id) =>
      DateTime.tryParse(_box?.get(id) ?? '');

  static Future<void> markShown(String id) async {
    await _box?.put(id, DateTime.now().toIso8601String());
  }
}
