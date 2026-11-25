import 'package:cheering/core/cache/json_codec.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/authentication/domain/entities/user.dart';

/// Access and refresh token pair issued at sign-in.
typedef AuthTokens = ({String accessToken, String refreshToken});

/// JSON mapping for the auth API. [user] is also used by the profile feature.
abstract final class AuthCodecs {
  static const user = JsonCodec<User>(decode: _user, encode: _userJson);

  /// Reads `tokens` from a sign-in response (`{data: {tokens: {...}}}`).
  static AuthTokens tokensFrom(Map<String, dynamic> response) {
    final data = response.object('data') ?? response;
    final tokens = data.object('tokens') ?? data;
    return (
      accessToken: tokens.string('access_token'),
      refreshToken: tokens.string('refresh_token'),
    );
  }

  /// Reads `message` from `{data: {message}}` or `{message}`.
  static String messageFrom(Map<String, dynamic> response, String fallback) =>
      (response.object('data') ?? response).stringOrNull('message') ?? fallback;

  static User _user(Map<String, dynamic> json) => User(
    id: json.string('id'),
    role:
        UserRole.values.asNameMap()[json.string('role').toLowerCase()] ??
        UserRole.unknown,
    email: json.string('email'),
    phone: json.stringOrNull('phone'),
    fullName: json.string('full_name'),
    avatarUrl: json.stringOrNull('avatar_url'),
    isEmailVerified: json.flag('is_email_verified'),
    isPhoneVerified: json.flag('is_phone_verified'),
  );

  static Map<String, dynamic> _userJson(User user) => {
    'id': user.id,
    'role': user.role.name.toUpperCase(),
    'email': user.email,
    'phone': user.phone,
    'full_name': user.fullName,
    'avatar_url': user.avatarUrl,
    'is_email_verified': user.isEmailVerified,
    'is_phone_verified': user.isPhoneVerified,
  };
}
