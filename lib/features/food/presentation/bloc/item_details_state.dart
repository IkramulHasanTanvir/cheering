import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/features/food/domain/entities/menu.dart';

@immutable
final class ItemDetailsState extends Equatable {
  const ItemDetailsState({
    required this.menuItem,
    this.selectedVariant,
    this.selectedAddOns = const [],
    this.isLoading = false,
    this.hasUserSelection = false,
  });

  final MenuItem menuItem;
  final MenuVariant? selectedVariant;
  final List<MenuAddOn> selectedAddOns;
  final bool isLoading;

  /// The user changed the variant or add-ons; loading must not undo that.
  final bool hasUserSelection;

  /// Price of one unit with the chosen variant and add-ons.
  double get unitPrice =>
      (selectedVariant?.price ?? menuItem.basePrice) +
      selectedAddOns.fold(0.0, (sum, addOn) => sum + addOn.price);

  ItemDetailsState copyWith({
    MenuItem? menuItem,
    MenuVariant? selectedVariant,
    List<MenuAddOn>? selectedAddOns,
    bool? isLoading,
    bool? hasUserSelection,
  }) => ItemDetailsState(
    menuItem: menuItem ?? this.menuItem,
    selectedVariant: selectedVariant ?? this.selectedVariant,
    selectedAddOns: selectedAddOns ?? this.selectedAddOns,
    isLoading: isLoading ?? this.isLoading,
    hasUserSelection: hasUserSelection ?? this.hasUserSelection,
  );

  @override
  List<Object?> get props => [
    menuItem,
    selectedVariant,
    selectedAddOns,
    isLoading,
    hasUserSelection,
  ];
}
