import 'package:cheering/features/food/domain/entities/menu.dart';

sealed class ItemDetailsEvent {
  const ItemDetailsEvent();
}

final class VariantSelected extends ItemDetailsEvent {
  const VariantSelected(this.variant);

  final MenuVariant variant;
}

final class AddOnToggled extends ItemDetailsEvent {
  const AddOnToggled(this.addOn);

  final MenuAddOn addOn;
}

/// Fetch the item's variants and add-ons when they were not included in the
/// list it was opened from (e.g. search results).
final class ItemDetailsRequested extends ItemDetailsEvent {
  const ItemDetailsRequested();
}
