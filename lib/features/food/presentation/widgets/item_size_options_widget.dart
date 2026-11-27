import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/core/widgets/widgets.dart';

class ItemSizeOptionsWidget extends StatelessWidget {
  const ItemSizeOptionsWidget({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
    required this.variants,
  });
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final List<MenuVariant> variants;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 24.r),
          child: Text(
            context.l10n.chooseVariant,
            style: context.textTheme.labelMedium.withColor(
              context.colors.textTertiary,
            ),
          ),
        ),
        CustomContainer(
          verticalMargin: 12.w,
          color: context.colors.white,
          radiusAll: 16.r,
          border: Border.all(color: context.colors.borderSecondary),
          child: Column(
            children: List.generate(
              variants.length,
              (i) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _VariantTile(
                    variant: variants[i],
                    isSelected: selectedIndex == i,
                    onTap: () => onChanged(i),
                  ),
                  if (i < variants.length - 1)
                    Divider(height: 1, color: context.colors.borderSecondary),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VariantTile extends StatelessWidget {
  const _VariantTile({
    required this.variant,
    required this.isSelected,
    required this.onTap,
  });

  final MenuVariant variant;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(variant.name, style: context.textTheme.titleSmall),
                SizedBox(height: 4.w),
                Text(
                  '৳${variant.price.toStringAsFixed(0)}',
                  style: context.textTheme.bodySmall.withColor(
                    context.colors.textTertiary,
                  ),
                ),
              ],
            ),
            CustomContainer(
              width: 20.r,
              height: 20.r,
              shape: BoxShape.circle,
              color: context.colors.white,
              borderWidth: isSelected ? 7 : 2,
              bordersColor: isSelected
                  ? context.colors.primary
                  : context.colors.borderSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
