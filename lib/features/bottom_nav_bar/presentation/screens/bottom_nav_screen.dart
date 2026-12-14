import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:upgrader/upgrader.dart';
import '../../../../core/config/app_update_config.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme_colors.dart';
import '../../../in_app_messages/presentation/helpers/in_app_message_presenter.dart';
import '../../data/models/nav_item_model.dart';
import 'widgets/bottom_nav_bar.dart';
import 'widgets/whatsapp_chat_fab.dart';

class BottomNavScreen extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const BottomNavScreen({super.key, required this.navigationShell});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) InAppMessagePresenter.show(context);
    });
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
      barrierDismissible: false,
      shouldPopScope: () => false,
      dialogStyle: defaultTargetPlatform == TargetPlatform.iOS
          ? UpgradeDialogStyle.cupertino
          : UpgradeDialogStyle.material,
      child: Scaffold(
        extendBody: true,
        backgroundColor: context.colors.background,
        body: widget.navigationShell,
        floatingActionButton: const WhatsAppChatFab(),
        bottomNavigationBar: BottomNavBar(
          navItems: NavItemModel.navItems,
          selectedIndex: widget.navigationShell.currentIndex,
          onItemSelected: _onTabSelected,
        ),
      ),
    );
  }
}
