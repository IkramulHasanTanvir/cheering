import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/storage/token_storage.dart';
import 'package:cheering/features/authentication/data/codecs/auth_codecs.dart';
import 'package:cheering/features/authentication/data/services/google_auth_service.dart';
import 'package:cheering/features/authentication/data/sources/auth_remote_source.dart';
import 'package:cheering/features/authentication/data/sources/device_biometrics.dart';
import 'package:cheering/features/authentication/domain/repositories/auth_repository.dart';

final class RemoteAuthRepository implements AuthRepository {
  const RemoteAuthRepository(
    this._remote,
    this._tokens,
    this._google,
    this._biometrics,
  );

  final AuthRemoteSource _remote;
  final TokenStorage _tokens;
  final GoogleAuthService _google;
  final DeviceBiometrics _biometrics;

  @override
  bool get hasSession => _tokens.hasSession;

  @override
  Future<String> sendOtp(String email, {String role = 'CUSTOMER'}) async =>
      (await _remote.sendOtp(email, role)).getOrThrow();

  @override
  Future<void> verifyOtp({
    required String email,
    required String code,
    required String password,
    required String fullName,
  }) async => _save(
    (await _remote.verifyOtp(
      email: email,
      code: code,
      password: password,
      fullName: fullName,
    )).getOrThrow(),
  );

  @override
  Future<void> login({required String email, required String password}) async =>
      _save((await _remote.login(email, password)).getOrThrow());

  @override
  Future<void> loginWithGoogle() async => _save(await _google.signIn());

  @override
  Future<void> loginWithBiometrics() async => _save(await _biometrics.signIn());

  @override
  Future<String> forgotPassword(String email) async =>
      (await _remote.forgotPassword(email)).getOrThrow();

  @override
  Future<String> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async => (await _remote.resetPassword(
    email: email,
    code: code,
    newPassword: newPassword,
  )).getOrThrow();

  @override
  Future<void> logout({bool allDevices = false}) async {
    final refreshToken = _tokens.refreshToken;
    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        (await _remote.logout(
          refreshToken,
          allDevices: allDevices,
        )).getOrThrow();
      }
    } finally {
      await _tokens.clear();
    }
  }

  Future<void> _save(AuthTokens tokens) {
    if (tokens.accessToken.isEmpty || tokens.refreshToken.isEmpty) {
      throw const UnknownException('The server did not return a session.');
    }
    return _tokens.save(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
  }
}
