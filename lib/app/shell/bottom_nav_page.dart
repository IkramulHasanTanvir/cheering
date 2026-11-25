import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:upgrader/upgrader.dart';

import 'package:cheering/core/config/app_update_config.dart';
import 'package:cheering/app/router/app_router.dart';
import 'package:cheering/core/theme/app_theme_colors.dart';
import 'package:cheering/app/shell/widgets/nav_items.dart';
import 'package:cheering/app/shell/widgets/bottom_nav_bar.dart';

class BottomNavPage extends StatefulWidget {
  const BottomNavPage({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  State<BottomNavPage> createState() => _BottomNavPageState();
}

class _BottomNavPageState extends State<BottomNavPage> {
  @override
  void initState() {
    super.initState();
  }

  void _onTabSelected(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return UpgradeAlert(
      upgrader: AppUpdateConfig.upgrader,
      navigatorKey: rootNavigatorKey,
      showIgnore: false,
      showLater: false,
      shouldPopScope: () => false,
      dialogStyle: defaultTargetPlatform == TargetPlatform.iOS
          ? UpgradeDialogStyle.cupertino
          : UpgradeDialogStyle.material,
      child: Scaffold(
        extendBody: true,
        backgroundColor: context.colors.background,
        body: widget.navigationShell,
        bottomNavigationBar: BottomNavBar(
          navItems: NavItem.navItems,
          selectedIndex: widget.navigationShell.currentIndex,
          onItemSelected: _onTabSelected,
        ),
      ),
    );
  }
}
