import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Access and refresh tokens, kept in the platform keystore and mirrored in
/// memory so the network layer can read them synchronously.
final class TokenStorage {
  TokenStorage._(this._storage, this._accessToken, this._refreshToken);

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  final FlutterSecureStorage _storage;
  String? _accessToken;
  String? _refreshToken;

  /// Loads stored tokens. A keystore that cannot be read (e.g. Android
  /// BAD_DECRYPT after a restore) is treated as "signed out" instead of
  /// crashing start-up.
  static Future<TokenStorage> open([
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  ]) async {
    try {
      return TokenStorage._(
        storage,
        await storage.read(key: _accessKey),
        await storage.read(key: _refreshKey),
      );
    } catch (e) {
      debugPrint('[TokenStorage] read failed, starting signed out: $e');
      return TokenStorage._(storage, null, null);
    }
  }

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;

  bool get hasSession => _refreshToken?.isNotEmpty ?? false;

  Future<void> save({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    await _storage.write(key: _accessKey, value: accessToken);
    await _storage.write(key: _refreshKey, value: refreshToken);
  }

  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
