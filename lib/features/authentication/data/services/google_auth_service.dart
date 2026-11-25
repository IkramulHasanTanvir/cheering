import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';

import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/config/app_config.dart';
import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/authentication/data/codecs/auth_codecs.dart';

/// Google sign-in through the backend's OAuth flow in a browser tab.
final class GoogleAuthService {
  const GoogleAuthService();

  Future<AuthTokens> signIn() async {
    try {
      final baseUrl = AppConfig.instance.baseUrl;
      final redirectUri = Uri.encodeComponent(ApiEndpoints.googleRedirectUri);
      final authorizeUrl =
          '$baseUrl${ApiEndpoints.googleAuthorize}?redirect=$redirectUri';

      final result = await FlutterWebAuth2.authenticate(
        url: authorizeUrl,
        callbackUrlScheme: ApiEndpoints.googleCallbackScheme,
      );

      // Tokens come back in the URL fragment:
      // crshop://auth/callback#access_token=xxx&refresh_token=yyy&token_type=Bearer&expires_in=1800
      final params = Uri.splitQueryString(Uri.parse(result).fragment);
      final accessToken = params['access_token'] ?? '';
      final refreshToken = params['refresh_token'] ?? '';

      if (accessToken.isEmpty || refreshToken.isEmpty) {
        final error = params['error'];
        throw BadRequestException(
          error ??
              'Failed to retrieve authentication tokens from Google login.',
        );
      }

      return (accessToken: accessToken, refreshToken: refreshToken);
    } on PlatformException catch (e) {
      if (e.code == 'CANCELED') {
        throw const CancelledException('Google sign-in was cancelled.');
      }
      throw BadRequestException(e.message ?? 'Google sign-in failed.');
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
