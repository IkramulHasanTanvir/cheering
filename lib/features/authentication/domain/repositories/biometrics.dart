import 'package:cheering/features/authentication/domain/entities/biometric_ui_kind.dart';

/// Biometric sign-in on this device (Face ID, fingerprint).
abstract interface class Biometrics {
  /// Which wording and icon to show.
  BiometricUiKind get kind;

  /// Biometric login was enabled and this device is enrolled on the server.
  bool get isLoginReady;

  /// The hardware is present and the user has enrolled a face or fingerprint.
  Future<bool> isAvailable();

  /// Scans the user and enrols this device for biometric login.
  ///
  /// Returns `false` when biometrics are not available on the device.
  Future<bool> enable();

  /// Forgets this device's biometric login.
  Future<void> disable();
}
