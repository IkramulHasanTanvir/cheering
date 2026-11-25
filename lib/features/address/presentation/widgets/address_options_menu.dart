import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cheering/core/theme/app_theme_colors.dart';

enum AddressMenuAction { edit, setDefault, delete }

Future<AddressMenuAction?> showAddressOptionsMenu({
  required BuildContext context,
  required Offset position,
  required bool isDefault,
}) {
  return showMenu<AddressMenuAction>(
    context: context,
    position: RelativeRect.fromLTRB(
      position.dx - 160.w,
      position.dy + 8.w,
      position.dx,
      position.dy,
    ),
    elevation: 4,
    constraints: BoxConstraints(maxWidth: 200.w, minWidth: 160.w),
    shadowColor: context.colors.black.withValues(alpha: 0.04),
    color: context.colors.background,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12.r),
      side: BorderSide(color: context.colors.borderTertiary),
    ),
    items: [
      _menuItem(
        context,
        value: AddressMenuAction.edit,
        icon: Icons.edit_outlined,
        label: context.l10n.edit,
      ),
      if (!isDefault)
        _menuItem(
          context,
          value: AddressMenuAction.setDefault,
          icon: Icons.star_outline_rounded,
          label: context.l10n.setAsDefault,
        ),
      _menuItem(
        context,
        value: AddressMenuAction.delete,
        icon: Icons.delete_outline_rounded,
        label: context.l10n.delete,
        isDestructive: true,
      ),
    ],
  );
}

PopupMenuItem<AddressMenuAction> _menuItem(
  BuildContext context, {
  required AddressMenuAction value,
  required IconData icon,
  required String label,
  bool isDestructive = false,
}) {
  final color = isDestructive
      ? context.colors.error
      : context.colors.textPrimary;

  return PopupMenuItem(
    value: value,
    height: 48.w,
    child: Row(
      children: [
        Icon(icon, size: 20.r, color: color),
        SizedBox(width: 12.w),
        Text(
          label,
          style: context.textTheme.labelLarge
              .withColor(color)
              ?.copyWith(fontSize: 15.r),
        ),
      ],
    ),
  );
}
