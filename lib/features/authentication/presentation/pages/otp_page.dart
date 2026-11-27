import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/features/authentication/authentication_routes.dart';

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/app_auth_title.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_event.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_state.dart';

class OtpPage extends StatefulWidget {
  const OtpPage({
    super.key,
    required this.email,
    this.isForgotPassword = false,
  });
  final String email;
  final bool isForgotPassword;

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final TextEditingController _otpController = TextEditingController();
  final ValueNotifier<int> _countdownNotifier = ValueNotifier<int>(30);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _countdownNotifier.value = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownNotifier.value > 0) {
        _countdownNotifier.value--;
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _countdownNotifier.dispose();
    super.dispose();
  }

  void _onConfirm(BuildContext context) {
    final otp = _otpController.text.trim();
    context.push(
      RoutePaths.setPassword,
      extra: SetPasswordPageArgs(
        email: widget.email,
        otp: otp,
        isForgotPassword: widget.isForgotPassword,
      ),
    );
  }

  void _onResend(BuildContext context) {
    if (_countdownNotifier.value > 0) return;
    _startTimer();
    if (widget.isForgotPassword) {
      context.read<AuthBloc>().add(
        ForgotPasswordRequested(email: widget.email),
      );
    } else {
      context.read<AuthBloc>().add(SendOtpRequested(email: widget.email));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) =>
          curr.status == AuthStatus.failure &&
          (curr.action == AuthAction.sendOtp ||
              curr.action == AuthAction.forgotPassword),
      listener: (context, state) {
        ToastMessageHelper.show(
          state.failure?.localized(context.l10n) ?? context.l10n.errorGeneric,
        );
      },
      child: SliverScaffold(
        sideContentPadding: 24.w,
        appBar: CustomSliverAppBar(
          expandedHeight: 144.w,
          flexibleChild: AppAuthTitle(
            title: context.l10n.enterOtp,
            subtitle: context.l10n.verificationCodeSent(widget.email),
          ),
        ),
        bodyList: [
          SizedBox(height: 24.w),

          /// PinCode Input Field
          Center(child: CustomPinCodeTextField(controller: _otpController)),

          SizedBox(height: 32.w),

          /// Confirm CTA Button
          CustomButton(
            label: context.l10n.confirmSubmit,
            onPressed: () => _onConfirm(context),
          ),

          SizedBox(height: 24.w),

          /// "Didn't receive code? Resend Code" Row with Timer
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                context.l10n.didnTReceiveCode,
                style: context.textTheme.bodyMedium.withColor(
                  context.colors.textSecondary,
                ),
              ),
              SizedBox(width: 6.w),
              ValueListenableBuilder<int>(
                valueListenable: _countdownNotifier,
                builder: (context, seconds, _) {
                  final isCounting = seconds > 0;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _onResend(context),
                    child: Text(
                      isCounting
                          ? context.l10n.resendIn(seconds)
                          : context.l10n.resendCode,
                      style: context.textTheme.titleSmall.withColor(
                        isCounting
                            ? context.colors.textPlaceholder
                            : context.colors.primary,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),

          SizedBox(height: 32.w),
        ],
      ),
    );
  }
}
