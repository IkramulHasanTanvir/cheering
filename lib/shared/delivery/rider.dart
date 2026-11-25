import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'package:cheering/core/cache/json_codec.dart';
import 'package:cheering/core/utils/json_read.dart';

/// The person delivering an order. Shown by orders, tracking and chat.
@immutable
final class Rider extends Equatable {
  const Rider({
    required this.id,
    required this.name,
    this.phone,
    this.photoUrl,
    this.ratingAvg,
    this.vehicleType,
  });

  /// Reads both the orders and the tracking API shapes.
  static const codec = JsonCodec<Rider>(decode: _decode, encode: _encode);

  final String id;
  final String name;
  final String? phone;
  final String? photoUrl;
  final double? ratingAvg;
  final String? vehicleType;

  static Rider _decode(Map<String, dynamic> json) => Rider(
    id: json.string('id'),
    name: json.stringOrNull('full_name') ?? json.string('name'),
    phone: json.stringOrNull('phone') ?? json.stringOrNull('phone_number'),
    photoUrl: json.stringOrNull('avatar_url') ?? json.stringOrNull('photo_url'),
    ratingAvg: json.numberOrNull('rating_avg'),
    vehicleType: json.stringOrNull('vehicle_type'),
  );

  static Map<String, dynamic> _encode(Rider rider) => {
    'id': rider.id,
    'full_name': rider.name,
    'phone': rider.phone,
    'avatar_url': rider.photoUrl,
    'rating_avg': rider.ratingAvg,
    'vehicle_type': rider.vehicleType,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    phone,
    photoUrl,
    ratingAvg,
    vehicleType,
  ];
}
