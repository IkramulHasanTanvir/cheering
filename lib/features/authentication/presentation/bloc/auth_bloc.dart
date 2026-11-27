import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/services/notification_service.dart';
import 'package:cheering/features/authentication/domain/repositories/auth_repository.dart';
import 'package:cheering/features/authentication/domain/repositories/biometrics.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_event.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_state.dart';

/// Sign-up, sign-in (password, Google, biometrics), password reset, logout.
///
/// Signing in or out only flips [AppRouterNotifier]; `SessionManager` loads
/// or clears everything else.
final class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._auth, this._biometrics, this._session, this._pushTokens)
    : super(
        AuthState(
          biometricKind: _biometrics.kind,
          canUseBiometricLogin: _biometrics.isLoginReady,
        ),
      ) {
    on<AuthSubmission>(_onSubmitted, transformer: droppable());
    on<BiometricsDeclined>(_onBiometricsDeclined, transformer: droppable());
    on<ToggleAuthMode>(
      (event, emit) => emit(
        AuthState(
          isSignUp: !state.isSignUp,
          biometricKind: state.biometricKind,
          canUseBiometricLogin: state.canUseBiometricLogin,
        ),
      ),
    );
  }

  final AuthRepository _auth;
  final Biometrics _biometrics;
  final AppRouterNotifier _session;
  final PushTokens _pushTokens;

  Future<void> _onSubmitted(
    AuthSubmission event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.started(event.action));
    try {
      await switch (event) {
        SendOtpRequested(:final email, :final role) => _auth.sendOtp(
          email,
          role: role,
        ),
        VerifyOtpRequested() => _signIn(
          () => _auth.verifyOtp(
            email: event.email,
            code: event.code,
            password: event.password,
            fullName: event.fullName,
          ),
          offerBiometrics: true,
        ),
        LoginRequested(:final email, :final password) => _signIn(
          () => _auth.login(email: email, password: password),
          offerBiometrics: true,
        ),
        GoogleLoginRequested() => _signIn(_auth.loginWithGoogle),
        BiometricLoginRequested() => _signIn(_auth.loginWithBiometrics),
        EnableBiometricsRequested() => _enableBiometrics(),
        ForgotPasswordRequested(:final email) => _auth.forgotPassword(email),
        ResetPasswordRequested() => _auth.resetPassword(
          email: event.email,
          code: event.code,
          newPassword: event.newPassword,
        ),
        LogoutRequested(:final allDevices) => _logout(allDevices),
      };
      emit(
        state.copyWith(
          status: AuthStatus.success,
          canUseBiometricLogin: _biometrics.isLoginReady,
          // A fresh sign-in screen next time.
          isSignUp: event is LogoutRequested ? false : null,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          failure: AppException.from(error),
        ),
      );
    }
  }

  Future<void> _signIn(
    Future<void> Function() signIn, {
    bool offerBiometrics = false,
  }) async {
    await signIn();
    if (offerBiometrics &&
        !_biometrics.isLoginReady &&
        await _biometrics.isAvailable()) {
      _session.setPendingBiometricOffer(true);
    }
    _session.updateAuth(isAuthenticated: true);
  }

  Future<void> _enableBiometrics() async {
    await _biometrics.enable();
  }

  /// Always ends the local session, even when the server call fails.
  Future<void> _logout(bool allDevices) async {
    try {
      await _pushTokens.unregister();
      await _auth.logout(allDevices: allDevices);
    } finally {
      _session.signOut();
    }
  }

  Future<void> _onBiometricsDeclined(
    BiometricsDeclined event,
    Emitter<AuthState> emit,
  ) async {
    await _biometrics.disable();
    emit(state.copyWith(canUseBiometricLogin: false));
  }
}
