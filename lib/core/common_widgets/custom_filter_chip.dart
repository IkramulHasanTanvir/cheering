import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomFilterChip extends StatelessWidget {
  const CustomFilterChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.padding,
    this.labelSize,
  });
  final String label;
  final double? labelSize;
  final bool isSelected;
  final VoidCallback onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        alignment: Alignment.center,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: padding ?? EdgeInsets.symmetric(horizontal: 16.w),
        margin: EdgeInsets.symmetric(vertical: 4.w),
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.primary
              : context.colors.background,
          borderRadius: BorderRadius.circular(44.r),
          border: isSelected
              ? null
              : Border.all(color: context.colors.borderTertiary),
        ),
        child: Center(
          child: Text(
            label,
            style: context.textTheme.titleSmall
                .withColor(
                  isSelected
                      ? context.colors.white
                      : context.colors.textSecondary,
                )
                ?.copyWith(
                  fontSize: labelSize ?? 12.r,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
