import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';

class NavItem {
  const NavItem({
    required this.icon,
    this.activeIcon,
    required this.label,
    this.badgeCount = 0,
    this.showBadgeDot = false,
  });
  final String icon;
  final String? activeIcon;

  /// Resolved with the current locale: `item.label(context.l10n)`.
  final String Function(AppLocalizations l10n) label;
  final int badgeCount;
  final bool showBadgeDot;

  static final navItems = [
    NavItem(
      label: (l) => l.food,
      icon: Assets.icons.food.path,
      activeIcon: Assets.icons.foodFil.path,
    ),
    /* NavItem(
      label: (l) => l.store,
      icon: Assets.icons.store.path,
      activeIcon: Assets.icons.storeFil.path,
    ),*/
    NavItem(
      label: (l) => l.order,
      icon: Assets.icons.order.path,
      activeIcon: Assets.icons.orderFil.path,
    ),
    NavItem(
      label: (l) => l.community,
      icon: Assets.icons.community.path,
      activeIcon: Assets.icons.communityFil.path,
    ),
    NavItem(
      label: (l) => l.profile,
      icon: Assets.icons.profile.path,
      activeIcon: Assets.icons.profileFil.path,
    ),
  ];
}
