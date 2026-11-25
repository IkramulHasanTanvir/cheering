import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/authentication/authentication.dart';
import 'package:cheering/features/profile/domain/repositories/profile_repository.dart';
import 'package:cheering/features/profile/presentation/bloc/profile_event.dart';
import 'package:cheering/features/profile/presentation/bloc/profile_state.dart';

/// App-wide profile of the signed-in user.
final class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._profile) : super(const ProfileState()) {
    on<ProfileRequested>(_onRequested, transformer: restartable());
    on<ProfileCleared>((event, emit) => emit(const ProfileState()));
    on<ProfileSaved>(_onSaved, transformer: droppable());
    on<AvatarPicked>(_onAvatarPicked, transformer: restartable());
    on<ProfileSaveReset>(
      (event, emit) => emit(
        state.copyWith(updateProfileStatus: UpdateProfileStatus.initial),
      ),
    );
    on<AvatarUploadReset>(
      (event, emit) =>
          emit(state.copyWith(uploadStatus: ProfileUploadStatus.initial)),
    );
  }

  final ProfileRepository _profile;

  Future<void> _onRequested(
    ProfileRequested event,
    Emitter<ProfileState> emit,
  ) async {
    if (!state.hasUser) emit(state.copyWith(status: ProfileStatus.loading));
    await emit.forEach<User>(
      _profile.watchProfile(),
      onData: (user) =>
          state.copyWith(status: ProfileStatus.success, user: user),
      // Keep showing the profile we have rather than an error.
      onError: (error, _) => state.hasUser
          ? state
          : state.copyWith(
              status: ProfileStatus.failure,
              failure: AppException.from(error),
            ),
    );
  }

  Future<void> _onSaved(ProfileSaved event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(updateProfileStatus: UpdateProfileStatus.loading));
    try {
      final user = await _profile.update(
        fullName: event.fullName,
        avatarUrl: event.avatarUrl,
        phone: event.phone,
      );
      emit(
        state.copyWith(
          updateProfileStatus: UpdateProfileStatus.success,
          user: user,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          updateProfileStatus: UpdateProfileStatus.failure,
          failure: AppException.from(error),
        ),
      );
    }
  }

  Future<void> _onAvatarPicked(
    AvatarPicked event,
    Emitter<ProfileState> emit,
  ) async {
    emit(
      state.copyWith(
        uploadStatus: ProfileUploadStatus.uploading,
        uploadProgress: 0,
      ),
    );
    try {
      final url = await _profile.uploadAvatar(
        event.file,
        // Progress callbacks fire per chunk; only whole-percent changes are
        // worth a rebuild.
        onProgress: (sent, total) {
          if (total <= 0 || emit.isDone) return;
          final progress = (sent * 100 ~/ total) / 100;
          if (progress != state.uploadProgress) {
            emit(state.copyWith(uploadProgress: progress));
          }
        },
      );
      emit(
        state.copyWith(
          uploadStatus: ProfileUploadStatus.success,
          uploadedImageUrl: url,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          uploadStatus: ProfileUploadStatus.failure,
          failure: AppException.from(error),
        ),
      );
    }
  }
}
