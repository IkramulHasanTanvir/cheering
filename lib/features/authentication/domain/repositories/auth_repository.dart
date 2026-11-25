/// Signing in and out. Successful sign-ins store the session; callers then
/// mark the app as signed in.
abstract interface class AuthRepository {
  /// Whether a session survived from a previous launch.
  bool get hasSession;

  /// Sends a sign-up code to [email]. Returns the server's message.
  Future<String> sendOtp(String email, {String role = 'CUSTOMER'});

  /// Creates the account with the emailed [code] and signs in.
  Future<void> verifyOtp({
    required String email,
    required String code,
    required String password,
    required String fullName,
  });

  Future<void> login({required String email, required String password});

  Future<void> loginWithGoogle();

  /// Signs in with this device's enrolled biometric key.
  Future<void> loginWithBiometrics();

  /// Emails a reset code. Returns the server's message.
  Future<String> forgotPassword(String email);

  /// Returns the server's confirmation message.
  Future<String> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  /// Ends the session on the server (best effort) and always locally.
  Future<void> logout({bool allDevices = false});
}
