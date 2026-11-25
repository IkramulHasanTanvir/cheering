import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

enum UserRole { customer, vendor, admin, unknown }

/// The signed-in person.
@immutable
final class User extends Equatable {
  const User({
    required this.id,
    required this.email,
    required this.fullName,
    this.role = UserRole.unknown,
    this.phone,
    this.avatarUrl,
    this.isEmailVerified = false,
    this.isPhoneVerified = false,
  });

  final String id;
  final UserRole role;
  final String email;
  final String? phone;
  final String fullName;
  final String? avatarUrl;
  final bool isEmailVerified;
  final bool isPhoneVerified;

  User copyWith({
    String? email,
    String? phone,
    String? fullName,
    String? avatarUrl,
  }) => User(
    id: id,
    role: role,
    email: email ?? this.email,
    phone: phone ?? this.phone,
    fullName: fullName ?? this.fullName,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    isEmailVerified: isEmailVerified,
    isPhoneVerified: isPhoneVerified,
  );

  @override
  List<Object?> get props => [
    id,
    role,
    email,
    phone,
    fullName,
    avatarUrl,
    isEmailVerified,
    isPhoneVerified,
  ];
}
