import 'dart:async';
import 'dart:io';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/services/notification_service.dart';
import 'package:cheering/core/storage/app_preferences.dart';
import 'package:cheering/features/authentication/authentication.dart';
import 'package:cheering/features/authentication/domain/entities/biometric_ui_kind.dart';
import 'package:cheering/features/authentication/domain/repositories/biometrics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

final class _FakeAuth implements AuthRepository {
  int loginCalls = 0;
  Completer<void>? loginGate;
  Object? logoutError;

  @override
  bool get hasSession => false;

  @override
  Future<void> login({required String email, required String password}) async {
    loginCalls++;
    await loginGate?.future;
  }

  @override
  Future<void> logout({bool allDevices = false}) async {
    if (logoutError != null) throw logoutError!;
  }

  @override
  Future<String> sendOtp(String email, {String role = 'CUSTOMER'}) async =>
      'sent';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _FakeBiometrics implements Biometrics {
  bool available = true;
  bool ready = false;
  int disableCalls = 0;

  @override
  BiometricUiKind get kind => BiometricUiKind.face;

  @override
  bool get isLoginReady => ready;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> enable() async => ready = true;

  @override
  Future<void> disable() async {
    disableCalls++;
    ready = false;
  }
}

final class _FakePushTokens implements PushTokens {
  int registered = 0;
  int unregistered = 0;

  @override
  Future<void> register() async => registered++;

  @override
  Future<void> unregister() async => unregistered++;
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late Directory dir;
  late _FakeAuth auth;
  late _FakeBiometrics biometrics;
  late _FakePushTokens push;
  late AppRouterNotifier session;
  late AuthBloc bloc;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('auth_test');
    Hive.init(dir.path);
    auth = _FakeAuth();
    biometrics = _FakeBiometrics();
    push = _FakePushTokens();
    session = AppRouterNotifier(await AppPreferences.open());
    bloc = AuthBloc(auth, biometrics, session, push);
  });

  tearDown(() async {
    await bloc.close();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('starts with the device biometric state', () {
    expect(bloc.state.biometricKind, BiometricUiKind.face);
    expect(bloc.state.canUseBiometricLogin, isFalse);
  });

  test('login signs in and offers biometrics', () async {
    bloc.add(const LoginRequested(email: 'a@b.c', password: 'x'));
    await _settle();

    expect(bloc.state.status, AuthStatus.success);
    expect(bloc.state.action, AuthAction.login);
    expect(session.isAuthenticated, isTrue);
    expect(session.pendingBiometricOffer, isTrue);
  });

  test('no biometric offer when already enrolled', () async {
    biometrics.ready = true;
    bloc.add(const LoginRequested(email: 'a@b.c', password: 'x'));
    await _settle();

    expect(session.pendingBiometricOffer, isFalse);
  });

  test('a double tap on sign in sends one request', () async {
    auth.loginGate = Completer<void>();
    bloc
      ..add(const LoginRequested(email: 'a@b.c', password: 'x'))
      ..add(const LoginRequested(email: 'a@b.c', password: 'x'));
    await _settle();
    auth.loginGate!.complete();
    await _settle();

    expect(auth.loginCalls, 1);
  });

  test('logout signs out locally even when the server fails', () async {
    session.updateAuth(isAuthenticated: true);
    auth.logoutError = const NetworkException();

    bloc.add(const LogoutRequested());
    await _settle();

    expect(session.isAuthenticated, isFalse);
    expect(bloc.state.status, AuthStatus.failure);
    expect(bloc.state.failure, isA<NetworkException>());
    expect(push.unregistered, 1);
  });

  test('declining biometrics forgets the device', () async {
    biometrics.ready = true;
    bloc.add(const BiometricsDeclined());
    await _settle();

    expect(biometrics.disableCalls, 1);
    expect(bloc.state.canUseBiometricLogin, isFalse);
  });

  test('enabling biometrics updates the login button state', () async {
    bloc.add(const EnableBiometricsRequested());
    await _settle();

    expect(bloc.state.canUseBiometricLogin, isTrue);
    expect(bloc.state.status, AuthStatus.success);
  });

  group('AuthCodecs', () {
    test('reads tokens from nested or flat responses', () {
      expect(
        AuthCodecs.tokensFrom({
          'data': {
            'tokens': {'access_token': 'a', 'refresh_token': 'r'},
          },
        }),
        (accessToken: 'a', refreshToken: 'r'),
      );
      expect(
        AuthCodecs.tokensFrom({'access_token': 'a', 'refresh_token': 'r'}),
        (accessToken: 'a', refreshToken: 'r'),
      );
    });

    test('user round-trips and maps the role', () {
      final user = AuthCodecs.user.decode({
        'id': 'u1',
        'role': 'CUSTOMER',
        'email': 'a@b.c',
        'full_name': 'A B',
        'is_email_verified': true,
      });
      expect(user.role, UserRole.customer);
      expect(AuthCodecs.user.decode(AuthCodecs.user.encode(user)), user);
    });
  });
}
