import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/features/authentication/data/codecs/auth_codecs.dart';
import 'package:cheering/features/authentication/data/services/biometric_key_service.dart';
import 'package:cheering/features/authentication/data/sources/auth_remote_source.dart';
import 'package:cheering/features/authentication/data/sources/biometric_store.dart';
import 'package:cheering/features/authentication/domain/entities/biometric_ui_kind.dart';
import 'package:cheering/features/authentication/domain/repositories/biometrics.dart';

/// Biometric login backed by `local_auth` and an ES256 device key.
///
/// Enrolling creates a key pair; the public key is registered with the server
/// and the private key stays in [BiometricStore]. Signing in signs a server
/// challenge with that key after a successful biometric scan.
final class DeviceBiometrics implements Biometrics {
  DeviceBiometrics(
    this._remote,
    this._store,
    this._keys, {
    LocalAuthentication? localAuth,
  }) : _localAuth = localAuth ?? LocalAuthentication();

  final AuthRemoteSource _remote;
  final BiometricStore _store;
  final BiometricKeyService _keys;
  final LocalAuthentication _localAuth;

  BiometricUiKind _kind = BiometricUiKind.combined;

  /// Reads which sensors exist so [kind] can be used synchronously. Call once
  /// at start-up.
  Future<void> loadKind() async {
    final types = await _guard(_localAuth.getAvailableBiometrics, const []);
    // Android reports `strong`/`weak` rather than the sensor, so only a
    // face-only device gets the Face ID wording.
    _kind = types.isEmpty
        ? BiometricUiKind.combined
        : types.contains(BiometricType.face) &&
              !types.contains(BiometricType.fingerprint)
        ? BiometricUiKind.face
        : BiometricUiKind.touch;
  }

  @override
  BiometricUiKind get kind => _kind;

  @override
  bool get isLoginReady => _store.isEnabled && _store.hasEnrollment;

  @override
  Future<bool> isAvailable() async {
    final (supported, enrolled) = await (
      _guard(_localAuth.isDeviceSupported, false),
      _guard(() => _localAuth.canCheckBiometrics, false),
    ).wait;
    return supported && enrolled;
  }

  @override
  Future<bool> enable() async {
    if (!await isAvailable()) {
      await _store.clear();
      return false;
    }
    await _scan('Please authenticate to enable biometric login for Cheering');

    final deviceId = _store.deviceId ?? _keys.createDeviceId();
    final keyPair = _keys.generateKeyPair();
    (await _remote.enableBiometrics(
      deviceId: deviceId,
      publicKey: keyPair.publicKeySpkiBase64,
    )).getOrThrow();
    await _store.saveEnrollment(
      deviceId: deviceId,
      privateKey: keyPair.privateKeyPkcs8Base64,
    );
    return true;
  }

  @override
  Future<void> disable() => _store.clear();

  /// Scans the user, then exchanges a signed server challenge for tokens.
  Future<AuthTokens> signIn() async {
    final deviceId = _store.deviceId;
    final privateKey = _store.privateKey;
    if (deviceId == null || privateKey == null || !_store.hasEnrollment) {
      throw const BadRequestException(
        'Biometric login is not set up. Enable it after signing in with password.',
      );
    }
    if (!await isAvailable()) {
      throw const BadRequestException(
        'Biometrics is not available or enrolled on this device.',
      );
    }
    await _scan('Scan fingerprint to log in to Cheering');

    final challenge = (await _remote.biometricChallenge(deviceId)).getOrThrow();
    if (challenge.isEmpty) {
      throw const BadRequestException(
        'Invalid biometric challenge from server.',
      );
    }
    return (await _remote.loginWithBiometrics(
      deviceId: deviceId,
      signature: _keys.signChallengeEs256Der(
        privateKeyPkcs8Base64: privateKey,
        challenge: challenge,
      ),
    )).getOrThrow();
  }

  /// Shows the system biometric prompt; throws when it is not passed.
  Future<void> _scan(String reason) async {
    final passed = await _guard(
      () => _localAuth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      ),
      false,
    );
    if (!passed) {
      throw const CancelledException(
        'Biometric verification cancelled or failed.',
      );
    }
  }

  /// Platform errors from `local_auth` mean "not available", not a crash.
  static Future<T> _guard<T>(Future<T> Function() call, T fallback) async {
    try {
      return await call();
    } on PlatformException {
      return fallback;
    }
  }
}
