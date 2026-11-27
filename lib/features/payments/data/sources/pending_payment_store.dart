import 'package:hive_flutter/hive_flutter.dart';

/// Remembers the one online payment this device is waiting on, so a
/// customer who paid and then closed the app still gets their order.
abstract interface class PendingPaymentStore {
  Future<String?> read();
  Future<void> save(String paymentId);
  Future<void> clear();
}

/// [PendingPaymentStore] in a small Hive box, opened on first use.
/// `Hive.initFlutter()` must have been called first.
final class HivePendingPaymentStore implements PendingPaymentStore {
  static const String _boxName = 'pending_payment';
  static const String _key = 'payment_id';

  Future<Box<String>>? _box;

  Future<Box<String>> get _opened => _box ??= Hive.openBox<String>(_boxName);

  @override
  Future<String?> read() async => (await _opened).get(_key);

  @override
  Future<void> save(String paymentId) async =>
      (await _opened).put(_key, paymentId);

  @override
  Future<void> clear() async => (await _opened).delete(_key);
}
