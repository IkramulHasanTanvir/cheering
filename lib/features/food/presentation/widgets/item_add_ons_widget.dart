import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/core/widgets/widgets.dart';

class ItemAddOnsWidget extends StatelessWidget {
  const ItemAddOnsWidget({
    super.key,
    required this.addOns,
    required this.selectedAddOns,
    required this.onToggle,
  });
  final List<MenuAddOn> addOns;
  final List<MenuAddOn> selectedAddOns;
  final ValueChanged<MenuAddOn> onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 6.r),
          child: Text(
            context.l10n.addOns,
            style: context.textTheme.labelMedium.withColor(
              context.colors.textTertiary,
            ),
          ),
        ),
        CustomContainer(
          verticalMargin: 12.w,
          color: context.colors.background,
          child: Column(
            children: [
              for (final addOn in addOns)
                _AddOnTile(
                  addOn: addOn,
                  isSelected: selectedAddOns.any((a) => a.id == addOn.id),
                  onTap: () => onToggle(addOn),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AddOnTile extends StatelessWidget {
  const _AddOnTile({
    required this.addOn,
    required this.isSelected,
    required this.onTap,
  });

  final MenuAddOn addOn;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(bottom: 16.w),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(addOn.name, style: context.textTheme.titleSmall),
                  SizedBox(height: 4.w),
                  Text(
                    '+৳${addOn.price.toStringAsFixed(0)}',
                    style: context.textTheme.bodySmall.withColor(
                      context.colors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 14.w),
            CustomContainer(
              width: 22.r,
              height: 22.r,
              color: isSelected ? context.colors.primary : Colors.transparent,
              border: isSelected
                  ? null
                  : Border.all(color: context.colors.borderSecondary, width: 2),
              radiusAll: 4.r,
              child: isSelected
                  ? Icon(Icons.check, size: 16.r, color: context.colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
