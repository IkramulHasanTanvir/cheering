import 'dart:async';
import 'dart:math' as math;

import 'package:cheering/core/constants/app_durations.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/theme/app_theme_colors.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/utils/assets/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

class WhatsAppChatFab extends StatefulWidget {
  const WhatsAppChatFab({super.key});

  static const String _phoneNumber = '8801878740266';

  @override
  State<WhatsAppChatFab> createState() => _WhatsAppChatFabState();
}

class _WhatsAppChatFabState extends State<WhatsAppChatFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  final ValueNotifier<bool> _showLabel = ValueNotifier(false);
  Timer? _labelTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    // Toggle the "Need help?" label every 5 seconds.
    _labelTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _showLabel.value = !_showLabel.value;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showLabel.value = true;
    });
  }

  @override
  void dispose() {
    _labelTimer?.cancel();
    _showLabel.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _openWhatsApp() async {
    HapticFeedback.selectionClick();
    final uri = Uri.parse('https://wa.me/${WhatsAppChatFab._phoneNumber}');

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication)
        .catchError((_) => false);
    if (!opened) ToastMessageHelper.show('Could not open WhatsApp');
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ValueListenableBuilder<bool>(
          valueListenable: _showLabel,
          builder: (_, visible, _) =>
              _HelpLabel(visible: visible, onTap: _openWhatsApp),
        ),
        SizedBox(width: 4.w),
        _buildButton(),
      ],
    );
  }

  Widget _buildButton() {
    final size = 56.w;
    final ring = 18.w;

    return SizedBox.square(
      dimension: size + ring,
      child: AnimatedBuilder(
        animation: _animController,
        builder: (context, child) {
          final t = _animController.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              // Pulse ring
              Container(
                width: size + ring * t,
                height: size + ring * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.primary.withValues(
                    alpha: 0.3 * (1 - t),
                  ),
                ),
              ),
              // Gentle float
              Transform.translate(
                offset: Offset(0, math.sin(t * 2 * math.pi) * 3.w),
                child: child,
              ),
            ],
          );
        },
        child: GestureDetector(
          onTap: _openWhatsApp,
          child: Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: context.colors.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 10.r,
                  offset: Offset(0, 4.w),
                ),
              ],
            ),
            child: Assets.lotties.simpleBot.lottie(fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}

class _HelpLabel extends StatelessWidget {
  final bool visible;
  final VoidCallback onTap;

  const _HelpLabel({required this.visible, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0.3, 0),
        duration: AppDurations.slow,
        curve: Curves.easeOutBack,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: AppDurations.normal,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.w),
              decoration: BoxDecoration(
                color: context.colors.background,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(14.r),
                  topRight: Radius.circular(14.r),
                  bottomLeft: Radius.circular(14.r),
                  bottomRight: Radius.circular(4.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10.r,
                    offset: Offset(0, 4.w),
                  ),
                ],
              ),
              child: Text(
                'Need help?',
                style: TextStyle(
                  fontFamily: FontFamily.sFPro,
                  color: context.colors.textPrimary,
                  fontSize: 12.r,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
