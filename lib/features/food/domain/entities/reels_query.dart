import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

@immutable
final class ReelsQuery extends Equatable {
  const ReelsQuery({
    this.lat,
    this.lng,
    this.restaurantId,
    this.limit = 20,
    this.offset = 0,
    this.sort,
  });
  final double? lat;
  final double? lng;
  final String? restaurantId;
  final int limit;
  final int offset;
  final String? sort;

  ReelsQuery copyWith({
    double? lat,
    double? lng,
    String? restaurantId,
    int? limit,
    int? offset,
    String? sort,
  }) {
    return ReelsQuery(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      restaurantId: restaurantId ?? this.restaurantId,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
      sort: sort ?? this.sort,
    );
  }

  @override
  List<Object?> get props => [lat, lng, restaurantId, limit, offset, sort];
}
