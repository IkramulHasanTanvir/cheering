import 'dart:io';

import 'package:cheering/core/cache/cache_keys.dart';
import 'package:cheering/core/cache/cache_policy.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/utils/mime_utils.dart';
import 'package:cheering/features/authentication/authentication_data.dart';
import 'package:cheering/features/profile/data/sources/profile_remote_source.dart';
import 'package:cheering/features/profile/domain/repositories/profile_repository.dart';

final class RemoteProfileRepository implements ProfileRepository {
  const RemoteProfileRepository(this._source, this._cache);

  final ProfileRemoteSource _source;
  final CacheService _cache;

  @override
  Stream<User> watchProfile() => _cache.watch(
    CacheKeys.profile,
    policy: AppCachePolicies.profile,
    codec: AuthCodecs.user,
    fetch: _source.profile,
  );

  @override
  Future<User> update({
    required String fullName,
    String? avatarUrl,
    String? phone,
  }) async {
    final user = (await _source.update(
      fullName: fullName,
      avatarUrl: avatarUrl,
      phone: phone,
    )).getOrThrow();
    await _cache.put(
      CacheKeys.profile,
      user,
      policy: AppCachePolicies.profile,
      codec: AuthCodecs.user,
    );
    return user;
  }

  @override
  Future<String> uploadAvatar(
    File file, {
    void Function(int sent, int total)? onProgress,
  }) async {
    final mediaType = getMediaTypeForFile(file.path);
    final fileType = mediaType == null
        ? 'image/jpeg'
        : '${mediaType.type}/${mediaType.subtype}';

    final upload = (await _source.presignUpload(
      fileName: file.uri.pathSegments.last,
      fileType: fileType,
    )).getOrThrow();
    (await _source.putFile(
      upload.uploadUrl,
      file,
      contentType: switch (upload.contentType) {
        final type? when type.isNotEmpty => type,
        _ => fileType,
      },
      onProgress: onProgress,
    )).getOrThrow();
    return upload.publicUrl;
  }
}
