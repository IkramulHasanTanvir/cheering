import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

@immutable
final class RestaurantsQuery extends Equatable {
  const RestaurantsQuery({
    this.lat,
    this.lng,
    this.radius,
    this.cuisine,
    this.category,
    this.isOpen,
    this.sort,
    this.maxDeliveryFee,
    this.minRating,
    this.q,
    this.limit = 20,
    this.offset = 0,
  });
  final double? lat;
  final double? lng;
  final int? radius;
  final String? cuisine;
  final String? category;
  final bool? isOpen;
  final String? sort;
  final int? maxDeliveryFee;
  final double? minRating;
  final String? q;
  final int limit;
  final int offset;

  RestaurantsQuery copyWith({
    double? lat,
    double? lng,
    int? radius,
    String? cuisine,
    String? category,
    bool? isOpen,
    String? sort,
    int? maxDeliveryFee,
    double? minRating,
    String? q,
    int? limit,
    int? offset,
  }) {
    return RestaurantsQuery(
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      radius: radius ?? this.radius,
      cuisine: cuisine ?? this.cuisine,
      category: category ?? this.category,
      isOpen: isOpen ?? this.isOpen,
      sort: sort ?? this.sort,
      maxDeliveryFee: maxDeliveryFee ?? this.maxDeliveryFee,
      minRating: minRating ?? this.minRating,
      q: q ?? this.q,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
    );
  }

  @override
  List<Object?> get props => [
    lat,
    lng,
    radius,
    cuisine,
    category,
    isOpen,
    sort,
    maxDeliveryFee,
    minRating,
    q,
    limit,
    offset,
  ];
}
