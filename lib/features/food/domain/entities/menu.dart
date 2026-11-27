import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

@immutable
final class MenuVariant extends Equatable {
  const MenuVariant({
    required this.id,
    required this.name,
    required this.price,
    required this.isDefault,
    required this.isAvailable,
  });
  final String id;
  final String name;
  final double price;
  final bool isDefault;
  final bool isAvailable;

  @override
  List<Object?> get props => [id, name, price, isDefault, isAvailable];
}

@immutable
final class MenuAddOn extends Equatable {
  const MenuAddOn({
    required this.id,
    required this.name,
    required this.price,
    required this.isAvailable,
  });
  final String id;
  final String name;
  final double price;
  final bool isAvailable;

  @override
  List<Object?> get props => [id, name, price, isAvailable];
}

@immutable
final class MenuItem extends Equatable {
  const MenuItem({
    required this.id,
    this.categoryId,
    required this.name,
    this.description,
    required this.basePrice,
    this.imageUrl,
    required this.isAvailable,
    this.isVeg,
    this.prepTimeMins,
    this.variants,
    this.addOns,
    this.restaurantId,
    this.restaurantName,
  });
  final String id;
  final String? categoryId;
  final String name;
  final String? description;
  final double basePrice;
  final String? imageUrl;
  final bool isAvailable;
  final bool? isVeg;
  final int? prepTimeMins;
  final List<MenuVariant>? variants;
  final List<MenuAddOn>? addOns;

  // For search results where restaurant details might be attached
  final String? restaurantId;
  final String? restaurantName;

  @override
  List<Object?> get props => [
    id,
    categoryId,
    name,
    description,
    basePrice,
    imageUrl,
    isAvailable,
    isVeg,
    prepTimeMins,
    variants,
    addOns,
    restaurantId,
    restaurantName,
  ];
}

@immutable
final class MenuCategory extends Equatable {
  const MenuCategory({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.items,
  });
  final String id;
  final String name;
  final int sortOrder;
  final List<MenuItem> items;

  @override
  List<Object?> get props => [id, name, sortOrder, items];
}
