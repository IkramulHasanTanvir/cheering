import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/domain/repositories/food_repository.dart';
import 'package:cheering/features/food/presentation/bloc/item_details_event.dart';
import 'package:cheering/features/food/presentation/bloc/item_details_state.dart';

/// Variant and add-on choice for one menu item. Starts from the matching cart
/// line, if any, so reopening an item shows what is in the cart.
final class ItemDetailsBloc extends Bloc<ItemDetailsEvent, ItemDetailsState> {
  ItemDetailsBloc(this._food, MenuItem menuItem, {this.cartItem})
    : super(
        _initial(
          menuItem,
          cartItem,
          isLoading: menuItem.variants == null && menuItem.restaurantId != null,
        ),
      ) {
    on<VariantSelected>(
      (event, emit) => emit(
        state.copyWith(selectedVariant: event.variant, hasUserSelection: true),
      ),
    );
    on<AddOnToggled>(_onAddOnToggled);
    on<ItemDetailsRequested>(_onRequested, transformer: droppable());
    if (state.isLoading) add(const ItemDetailsRequested());
  }

  final FoodRepository _food;
  final CartItem? cartItem;

  static ItemDetailsState _initial(
    MenuItem item,
    CartItem? cartItem, {
    bool isLoading = false,
  }) {
    final variants = item.variants ?? const [];
    final addOnIds = cartItem?.addOnIds ?? const [];
    return ItemDetailsState(
      menuItem: item,
      selectedVariant: variants.isEmpty
          ? null
          : variants.where((v) => v.id == cartItem?.variantId).firstOrNull ??
                variants.where((v) => v.isDefault).firstOrNull ??
                variants.first,
      selectedAddOns: [
        for (final addOn in item.addOns ?? const <MenuAddOn>[])
          if (addOnIds.contains(addOn.id)) addOn,
      ],
      isLoading: isLoading,
    );
  }

  void _onAddOnToggled(AddOnToggled event, Emitter<ItemDetailsState> emit) {
    final selected = state.selectedAddOns.any((a) => a.id == event.addOn.id);
    emit(
      state.copyWith(
        selectedAddOns: selected
            ? [
                for (final a in state.selectedAddOns)
                  if (a.id != event.addOn.id) a,
              ]
            : [...state.selectedAddOns, event.addOn],
        hasUserSelection: true,
      ),
    );
  }

  Future<void> _onRequested(
    ItemDetailsRequested event,
    Emitter<ItemDetailsState> emit,
  ) async {
    final restaurantId = state.menuItem.restaurantId;
    MenuItem? full;
    if (restaurantId != null) {
      try {
        // Reuses the restaurant's cached menu when it was opened before.
        final menu = await _food.watchMenu(restaurantId).first;
        full = menu
            .expand((category) => category.items)
            .where((item) => item.id == state.menuItem.id)
            .firstOrNull;
      } catch (_) {
        // Fall back to what we already have; the item is still orderable.
      }
    }
    if (full == null) {
      emit(state.copyWith(isLoading: false));
    } else if (state.hasUserSelection) {
      emit(state.copyWith(menuItem: full, isLoading: false));
    } else {
      emit(_initial(full, cartItem));
    }
  }
}
