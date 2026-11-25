import 'dart:io';

sealed class ProfileEvent {
  const ProfileEvent();
}

/// Load (or refresh) the signed-in user's profile.
final class ProfileRequested extends ProfileEvent {
  const ProfileRequested();
}

/// The session ended; forget the previous user's profile.
final class ProfileCleared extends ProfileEvent {
  const ProfileCleared();
}

/// The user saved the account settings form.
final class ProfileSaved extends ProfileEvent {
  const ProfileSaved({required this.fullName, this.avatarUrl, this.phone});

  final String fullName;
  final String? avatarUrl;
  final String? phone;
}

/// The user picked and cropped a new avatar; upload it. The URL is used on
/// the next [ProfileSaved].
final class AvatarPicked extends ProfileEvent {
  const AvatarPicked(this.file);

  final File file;
}

/// The UI showed the save result.
final class ProfileSaveReset extends ProfileEvent {
  const ProfileSaveReset();
}

/// The UI showed the upload result.
final class AvatarUploadReset extends ProfileEvent {
  const AvatarUploadReset();
}
