import 'dart:async';
import 'dart:io';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/authentication/authentication.dart';
import 'package:cheering/features/profile/domain/repositories/profile_repository.dart';
import 'package:cheering/features/profile/profile.dart';
import 'package:flutter_test/flutter_test.dart';

const _user = User(id: 'u1', email: 'a@b.c', fullName: 'A');

final class _FakeProfile implements ProfileRepository {
  StreamController<User>? profile;
  Object? updateError;

  @override
  Stream<User> watchProfile() => (profile = StreamController<User>()).stream;

  @override
  Future<User> update({
    required String fullName,
    String? avatarUrl,
    String? phone,
  }) async {
    if (updateError != null) throw updateError!;
    return _user.copyWith(fullName: fullName, avatarUrl: avatarUrl);
  }

  @override
  Future<String> uploadAvatar(
    File file, {
    void Function(int sent, int total)? onProgress,
  }) async {
    // 1000 chunk callbacks, as a large upload would produce.
    for (var sent = 0; sent <= 1000; sent++) {
      onProgress?.call(sent, 1000);
    }
    return 'https://cdn/avatar.jpg';
  }
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late _FakeProfile repository;
  late ProfileBloc bloc;

  setUp(() {
    repository = _FakeProfile();
    bloc = ProfileBloc(repository);
  });
  tearDown(() => bloc.close());

  test('a refresh error keeps the profile on screen', () async {
    bloc.add(const ProfileRequested());
    await _settle();
    repository.profile!.add(_user);
    await _settle();
    repository.profile!.addError(const NetworkException());
    await _settle();

    expect(bloc.state.user, _user);
    expect(bloc.state.status, ProfileStatus.success);
  });

  test('upload progress is emitted in whole percents only', () async {
    final progress = <double>[];
    final sub = bloc.stream.listen((s) => progress.add(s.uploadProgress));

    bloc.add(AvatarPicked(File('avatar.jpg')));
    await _settle();
    await _settle();
    await sub.cancel();

    expect(progress.toSet().length, lessThanOrEqualTo(102));
    expect(bloc.state.uploadStatus, ProfileUploadStatus.success);
    expect(bloc.state.uploadedImageUrl, 'https://cdn/avatar.jpg');
  });

  test('saving reports a typed failure', () async {
    repository.updateError = const ConflictException('Phone already used');
    bloc.add(const ProfileSaved(fullName: 'B'));
    await _settle();

    expect(bloc.state.updateProfileStatus, UpdateProfileStatus.failure);
    expect(bloc.state.failure?.message, 'Phone already used');
  });
}
