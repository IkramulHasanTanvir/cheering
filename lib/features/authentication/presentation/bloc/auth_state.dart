import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/authentication/domain/entities/biometric_ui_kind.dart';

enum AuthStatus { initial, loading, success, failure }

/// The request the current [AuthState.status] belongs to.
enum AuthAction {
  none,
  sendOtp,
  verifyOtp,
  login,
  googleLogin,
  biometricLogin,
  enableBiometrics,
  forgotPassword,
  resetPassword,
  logout,
}

@immutable
final class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.action = AuthAction.none,
    this.isSignUp = false,
    this.failure,
    this.biometricKind = BiometricUiKind.combined,
    this.canUseBiometricLogin = false,
  });

  final AuthStatus status;
  final AuthAction action;

  /// Sign-up rather than sign-in on the email screen.
  final bool isSignUp;
  final AppException? failure;

  /// Wording and icon for this device's biometrics.
  final BiometricUiKind biometricKind;

  /// Whether the "Continue with Face ID / Touch ID" button can be offered.
  final bool canUseBiometricLogin;

  bool get isLoading => status == AuthStatus.loading;

  bool isRunning(AuthAction action) => isLoading && this.action == action;

  bool get isSendOtpLoading => isRunning(AuthAction.sendOtp);
  bool get isVerifyOtpLoading => isRunning(AuthAction.verifyOtp);
  bool get isLoginLoading => isRunning(AuthAction.login);
  bool get isGoogleLoading => isRunning(AuthAction.googleLogin);
  bool get isBiometricLoginLoading => isRunning(AuthAction.biometricLogin);
  bool get isEnableBiometricsLoading => isRunning(AuthAction.enableBiometrics);
  bool get isForgotPasswordLoading => isRunning(AuthAction.forgotPassword);
  bool get isResetPasswordLoading => isRunning(AuthAction.resetPassword);
  bool get isLogoutLoading => isRunning(AuthAction.logout);

  /// A copy for a new request: previous result and error are dropped.
  AuthState started(AuthAction action) => AuthState(
    status: AuthStatus.loading,
    action: action,
    isSignUp: isSignUp,
    biometricKind: biometricKind,
    canUseBiometricLogin: canUseBiometricLogin,
  );

  AuthState copyWith({
    AuthStatus? status,
    bool? isSignUp,
    AppException? failure,
    bool? canUseBiometricLogin,
  }) => AuthState(
    status: status ?? this.status,
    action: action,
    isSignUp: isSignUp ?? this.isSignUp,
    failure: failure ?? this.failure,
    biometricKind: biometricKind,
    canUseBiometricLogin: canUseBiometricLogin ?? this.canUseBiometricLogin,
  );

  @override
  List<Object?> get props => [
    status,
    action,
    isSignUp,
    failure,
    biometricKind,
    canUseBiometricLogin,
  ];
}
