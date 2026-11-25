import 'package:cheering/features/authentication/presentation/bloc/auth_state.dart';

sealed class AuthEvent {
  const AuthEvent();
}

/// A request to the server. While one is running, further submissions are
/// ignored, so a double tap cannot sign in or send a code twice.
sealed class AuthSubmission extends AuthEvent {
  const AuthSubmission();

  /// Which button shows a spinner and which result the UI waits for.
  AuthAction get action;
}

/// The user entered an email to sign up; send the verification code.
final class SendOtpRequested extends AuthSubmission {
  const SendOtpRequested({required this.email, this.role = 'CUSTOMER'});

  final String email;
  final String role;

  @override
  AuthAction get action => AuthAction.sendOtp;
}

/// The user finished sign-up with the emailed code.
final class VerifyOtpRequested extends AuthSubmission {
  const VerifyOtpRequested({
    required this.email,
    required this.code,
    required this.password,
    required this.fullName,
  });

  final String email;
  final String code;
  final String password;
  final String fullName;

  @override
  AuthAction get action => AuthAction.verifyOtp;
}

final class LoginRequested extends AuthSubmission {
  const LoginRequested({required this.email, required this.password});

  final String email;
  final String password;

  @override
  AuthAction get action => AuthAction.login;
}

final class GoogleLoginRequested extends AuthSubmission {
  const GoogleLoginRequested();

  @override
  AuthAction get action => AuthAction.googleLogin;
}

final class BiometricLoginRequested extends AuthSubmission {
  const BiometricLoginRequested();

  @override
  AuthAction get action => AuthAction.biometricLogin;
}

final class EnableBiometricsRequested extends AuthSubmission {
  const EnableBiometricsRequested();

  @override
  AuthAction get action => AuthAction.enableBiometrics;
}

final class ForgotPasswordRequested extends AuthSubmission {
  const ForgotPasswordRequested({required this.email});

  final String email;

  @override
  AuthAction get action => AuthAction.forgotPassword;
}

final class ResetPasswordRequested extends AuthSubmission {
  const ResetPasswordRequested({
    required this.email,
    required this.code,
    required this.newPassword,
  });

  final String email;
  final String code;
  final String newPassword;

  @override
  AuthAction get action => AuthAction.resetPassword;
}

final class LogoutRequested extends AuthSubmission {
  const LogoutRequested({this.allDevices = false});

  final bool allDevices;

  @override
  AuthAction get action => AuthAction.logout;
}

/// The user declined biometric login ("maybe later").
final class BiometricsDeclined extends AuthEvent {
  const BiometricsDeclined();
}

final class ToggleAuthMode extends AuthEvent {
  const ToggleAuthMode();
}
