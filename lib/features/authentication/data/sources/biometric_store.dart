import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// This device's biometric login enrollment, in the platform keystore.
///
/// Survives logout: the device stays enrolled on the server, so the user can
/// sign in with biometrics next time.
final class BiometricStore {
  BiometricStore._(
    this._storage, {
    required this._isEnabled,
    required this._deviceId,
    required this._privateKey,
  });

  // Keys are unchanged from older versions, so existing enrollments remain.
  static const _enabledKey = 'is_biometric_enabled';
  static const _deviceIdKey = 'biometric_device_id';
  static const _privateKeyKey = 'biometric_private_key_pkcs8';

  final FlutterSecureStorage _storage;
  bool _isEnabled;
  String? _deviceId;
  String? _privateKey;

  static Future<BiometricStore> open([
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  ]) async {
    try {
      final (enabled, deviceId, privateKey) = await (
        storage.read(key: _enabledKey),
        storage.read(key: _deviceIdKey),
        storage.read(key: _privateKeyKey),
      ).wait;
      return BiometricStore._(
        storage,
        isEnabled: enabled == 'true',
        deviceId: deviceId,
        privateKey: privateKey,
      );
    } catch (e) {
      debugPrint('[BiometricStore] read failed, treating as not enrolled: $e');
      return BiometricStore._(
        storage,
        isEnabled: false,
        deviceId: null,
        privateKey: null,
      );
    }
  }

  bool get isEnabled => _isEnabled;

  /// Server-side id of this device, kept across re-enrollments.
  String? get deviceId => _deviceId;

  /// PKCS#8, base64. Signs the server's login challenges.
  String? get privateKey => _privateKey;

  bool get hasEnrollment =>
      (_deviceId?.isNotEmpty ?? false) && (_privateKey?.isNotEmpty ?? false);

  Future<void> saveEnrollment({
    required String deviceId,
    required String privateKey,
  }) async {
    _deviceId = deviceId;
    _privateKey = privateKey;
    _isEnabled = true;
    await _storage.write(key: _deviceIdKey, value: deviceId);
    await _storage.write(key: _privateKeyKey, value: privateKey);
    await _storage.write(key: _enabledKey, value: 'true');
  }

  Future<void> clear() async {
    _isEnabled = false;
    _deviceId = null;
    _privateKey = null;
    await _storage.delete(key: _enabledKey);
    await _storage.delete(key: _deviceIdKey);
    await _storage.delete(key: _privateKeyKey);
  }
}
