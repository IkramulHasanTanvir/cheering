import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/custom_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cheering/core/theme/app_theme_colors.dart';
import 'package:cheering/features/address/domain/entities/address.dart';

class SaveAsTypeSelector extends StatelessWidget {
  const SaveAsTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AddressType selected;
  final ValueChanged<AddressType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.saveAs,
          style: context.textTheme.bodyMedium.withColor(
            context.colors.textTertiary,
          ),
        ),
        SizedBox(height: 12.w),
        Row(
          children: [
            Expanded(
              child: _TypeChip(
                label: context.l10n.homeTitle,
                icon: Icons.home_outlined,
                selected: selected == AddressType.home,
                onTap: () => onChanged(AddressType.home),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _TypeChip(
                label: context.l10n.work,
                icon: Icons.work_outline_rounded,
                selected: selected == AddressType.work,
                onTap: () => onChanged(AddressType.work),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _TypeChip(
                label: context.l10n.other,
                selected: selected == AddressType.other,
                onTap: () => onChanged(AddressType.other),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? context.colors.primary.withValues(alpha: 0.1)
        : context.colors.bgSecondary;
    final fg = selected ? context.colors.primary : context.colors.textSecondary;

    return CustomContainer(
      onTap: onTap,
      color: bg,
      radiusAll: 99,
      paddingHorizontal: 12.w,
      paddingVertical: 8.w,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18.r, color: fg),
            SizedBox(width: 8.w),
          ],
          Text(label, style: context.textTheme.labelLarge.withColor(fg)),
        ],
      ),
    );
  }
}
