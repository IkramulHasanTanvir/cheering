import 'dart:io';

import 'package:cheering/features/authentication/authentication_domain.dart';

/// The signed-in user's profile.
abstract interface class ProfileRepository {
  /// Cached profile first, then the server's when it changed.
  Stream<User> watchProfile();

  /// Replaces the editable fields. A `null` or empty [avatarUrl] or [phone]
  /// clears it on the server. Throws `ConflictException` when the phone
  /// number belongs to another account.
  Future<User> update({
    required String fullName,
    String? avatarUrl,
    String? phone,
  });

  /// Uploads an avatar image and returns its public URL.
  Future<String> uploadAvatar(
    File file, {
    void Function(int sent, int total)? onProgress,
  });
}
