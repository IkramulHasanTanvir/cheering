import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

@immutable
final class Cuisine extends Equatable {
  const Cuisine({
    required this.name,
    required this.restaurantCount,
    this.imageUrl,
  });
  final String name;
  final int restaurantCount;
  final String? imageUrl;

  @override
  List<Object?> get props => [name, restaurantCount, imageUrl];
}
