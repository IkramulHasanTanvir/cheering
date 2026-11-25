import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/authentication/data/codecs/auth_codecs.dart';

final class AuthRemoteSource {
  const AuthRemoteSource(this._client);

  final IApiClient _client;

  Future<ApiResult<String>> sendOtp(String email, String role) => _post(
    ApiEndpoints.sendOtp,
    {'email': email, 'role': role},
    (json) => AuthCodecs.messageFrom(json, 'OTP sent'),
  );

  Future<ApiResult<AuthTokens>> verifyOtp({
    required String email,
    required String code,
    required String password,
    required String fullName,
  }) => _post(ApiEndpoints.verifyOtp, {
    'email': email,
    'code': code,
    'password': password,
    'full_name': fullName,
  }, AuthCodecs.tokensFrom);

  Future<ApiResult<AuthTokens>> login(String email, String password) => _post(
    ApiEndpoints.login,
    {'email': email, 'password': password},
    AuthCodecs.tokensFrom,
  );

  Future<ApiResult<String>> forgotPassword(String email) => _post(
    ApiEndpoints.forgotPassword,
    {'email': email},
    (json) => AuthCodecs.messageFrom(json, ''),
  );

  Future<ApiResult<String>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _post(
    ApiEndpoints.resetPassword,
    {'email': email, 'code': code, 'new_password': newPassword},
    (json) => AuthCodecs.messageFrom(json, 'Password updated'),
  );

  /// Registers this device's public key. Requires a signed-in user.
  Future<ApiResult<void>> enableBiometrics({
    required String deviceId,
    required String publicKey,
    String? deviceName,
  }) => _client.post(
    ApiEndpoints.biometricsEnable,
    body: {
      'device_id': deviceId,
      'public_key': publicKey,
      'algorithm': 'ES256',
      'device_name': ?deviceName,
    },
    fromJson: (_) {},
  );

  /// Returns the challenge string the device must sign.
  Future<ApiResult<String>> biometricChallenge(String deviceId) => _post(
    ApiEndpoints.biometricsChallenge,
    {'device_id': deviceId},
    (json) => (json.object('data') ?? json).string('challenge'),
  );

  Future<ApiResult<AuthTokens>> loginWithBiometrics({
    required String deviceId,
    required String signature,
  }) => _post(ApiEndpoints.biometricsLogin, {
    'device_id': deviceId,
    'signature': signature,
  }, AuthCodecs.tokensFrom);

  Future<ApiResult<void>> logout(
    String refreshToken, {
    required bool allDevices,
  }) => _client.post(
    ApiEndpoints.logout,
    body: {'refresh_token': refreshToken, 'all_devices': allDevices},
    fromJson: (_) {},
  );

  /// An unauthenticated POST whose JSON object body is parsed by [parse].
  Future<ApiResult<T>> _post<T>(
    String path,
    Map<String, dynamic> body,
    T Function(Map<String, dynamic> json) parse,
  ) => _client.post(
    path,
    body: body,
    requiresAuth: false,
    fromJson: (json) => parse(json as Map<String, dynamic>),
  );
}
