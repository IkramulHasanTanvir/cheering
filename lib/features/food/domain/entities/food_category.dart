import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

@immutable
final class FoodCategory extends Equatable {
  const FoodCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.imageUrl,
    required this.restaurantCount,
  });
  final String id;
  final String name;
  final String slug;
  final String? imageUrl;
  final int restaurantCount;

  @override
  List<Object?> get props => [id, name, slug, imageUrl, restaurantCount];
}
