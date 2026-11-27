import 'dart:io';

import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/authentication/authentication_data.dart';

/// Where to PUT a file, and the URL it will be served from afterwards.
typedef PresignedUpload = ({
  String uploadUrl,
  String publicUrl,
  String? contentType,
});

final class ProfileRemoteSource {
  const ProfileRemoteSource(this._client);

  final IApiClient _client;

  Future<ApiResult<User>> profile() =>
      _client.get(ApiEndpoints.currentUser, fromJson: _user);

  /// PUT replaces the profile; omitted fields are cleared.
  Future<ApiResult<User>> update({
    required String fullName,
    String? avatarUrl,
    String? phone,
  }) => _client.put(
    ApiEndpoints.profile,
    body: {
      'full_name': fullName,
      if (avatarUrl?.trim() case final url? when url.isNotEmpty)
        'avatar_url': url,
      if (phone?.trim() case final number? when number.isNotEmpty)
        'phone': number,
    },
    fromJson: _user,
  );

  Future<ApiResult<PresignedUpload>> presignUpload({
    required String fileName,
    required String fileType,
  }) => _client.post(
    ApiEndpoints.presignedUpload,
    body: {'file_type': fileType, 'file_name': fileName},
    fromJson: (json) {
      final map = json as Map<String, dynamic>;
      final data = map.object('data') ?? map;
      return (
        uploadUrl: data.string('upload_url'),
        publicUrl: data.string('public_url'),
        contentType: data.object('headers')?.stringOrNull('Content-Type'),
      );
    },
  );

  /// Streams the file straight to storage (Cloudflare R2).
  Future<ApiResult<void>> putFile(
    String url,
    File file, {
    required String contentType,
    void Function(int sent, int total)? onProgress,
  }) async => _client.putBinary(
    url,
    stream: file.openRead(),
    length: await file.length(),
    contentType: contentType,
    onSendProgress: onProgress,
  );

  static User _user(dynamic json) {
    final map = json as Map<String, dynamic>;
    return AuthCodecs.user.decode(map.object('data') ?? map);
  }
}
