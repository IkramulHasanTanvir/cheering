import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/authentication/authentication.dart';

enum ProfileStatus { initial, loading, success, failure }

enum UpdateProfileStatus { initial, loading, success, failure }

enum ProfileUploadStatus { initial, uploading, success, failure }

@immutable
final class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.updateProfileStatus = UpdateProfileStatus.initial,
    this.uploadStatus = ProfileUploadStatus.initial,
    this.user,
    this.failure,
    this.uploadedImageUrl,
    this.uploadProgress = 0,
  });

  final ProfileStatus status;
  final UpdateProfileStatus updateProfileStatus;
  final ProfileUploadStatus uploadStatus;
  final User? user;
  final AppException? failure;

  /// The new avatar, uploaded but not yet saved to the profile.
  final String? uploadedImageUrl;

  /// 0..1, updated in whole-percent steps.
  final double uploadProgress;

  bool get hasUser => user != null;
  bool get isLoadProfileLoading => status == ProfileStatus.loading;
  bool get isUpdateProfileLoading =>
      updateProfileStatus == UpdateProfileStatus.loading;

  ProfileState copyWith({
    ProfileStatus? status,
    UpdateProfileStatus? updateProfileStatus,
    ProfileUploadStatus? uploadStatus,
    User? user,
    AppException? failure,
    String? uploadedImageUrl,
    double? uploadProgress,
  }) => ProfileState(
    status: status ?? this.status,
    updateProfileStatus: updateProfileStatus ?? this.updateProfileStatus,
    uploadStatus: uploadStatus ?? this.uploadStatus,
    user: user ?? this.user,
    failure: failure ?? this.failure,
    uploadedImageUrl: uploadedImageUrl ?? this.uploadedImageUrl,
    uploadProgress: uploadProgress ?? this.uploadProgress,
  );

  @override
  List<Object?> get props => [
    status,
    updateProfileStatus,
    uploadStatus,
    user,
    failure,
    uploadedImageUrl,
    uploadProgress,
  ];
}
