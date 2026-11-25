import 'package:cheering/features/authentication/authentication_routes.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/utils/validators.dart';
import 'package:cheering/core/widgets/app_auth_title.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_event.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_state.dart';

class SetPasswordPage extends StatefulWidget {
  const SetPasswordPage({
    super.key,
    required this.email,
    required this.otp,
    this.isForgotPassword = false,
  });
  final String email;
  final String otp;
  final bool isForgotPassword;

  @override
  State<SetPasswordPage> createState() => _SetPasswordPageState();
}

class _SetPasswordPageState extends State<SetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String get _password => _passwordController.text;

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (widget.isForgotPassword) {
      context.read<AuthBloc>().add(
        ResetPasswordRequested(
          email: widget.email,
          code: widget.otp,
          newPassword: _password,
        ),
      );
      return;
    }
    context.push(
      RoutePaths.about,
      extra: AboutPageArgs(
        email: widget.email,
        otp: widget.otp,
        password: _password,
      ),
    );
  }

  void _showResetSuccessDialog() {
    showDialog<void>(
      barrierDismissible: false,
      context: context,
      builder: (dialogContext) => CustomDialog(
        icon: Assets.icons.orderCompleted.svg(height: 80.r, width: 80.r),
        title: context.l10n.passwordChanged,
        description: context.l10n.yourPasswordHasBeenUpdated,
        buttonLabel: 'Login Now',
        onTapButton: () => dialogContext.go(RoutePaths.login),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) =>
          widget.isForgotPassword &&
          curr.action == AuthAction.resetPassword &&
          prev.status != curr.status,
      listener: (context, state) {
        switch (state.status) {
          case AuthStatus.failure:
            ToastMessageHelper.show(
              state.failure?.message ??
                  'Failed to reset password. Please try again.',
            );
          case AuthStatus.success:
            _showResetSuccessDialog();
          default:
            break;
        }
      },
      child: SliverScaffold(
        sideContentPadding: 24.w,
        appBar: CustomSliverAppBar(
          backgroundColor: context.colors.background.withValues(alpha: 0.4),
          expandedHeight: 144.w,
          flexibleChild: AppAuthTitle(
            title: context.l10n.setPassword,
            subtitle: context.l10n.enterYourDesiredPasswordIn,
          ),
        ),
        bodyList: [
          SizedBox(height: 16.w),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CustomTextField.password(
                  controller: _passwordController,
                  labelText: context.l10n.newPassword,
                  hintText: '••••••••',
                  textInputAction: TextInputAction.next,
                ),
                SizedBox(height: 24.w),
                CustomTextField.password(
                  controller: _confirmPasswordController,
                  labelText: context.l10n.reEnterPassword,
                  hintText: '••••••••',
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _onSubmit(),
                  validator: FieldValidator.of(
                    ValidatorType.confirmPassword,
                    matchController: _passwordController,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.w),
          if (widget.isForgotPassword)
            BlocBuilder<AuthBloc, AuthState>(
              buildWhen: (prev, curr) =>
                  prev.isResetPasswordLoading != curr.isResetPasswordLoading,
              builder: (context, state) {
                return CustomButton(
                  label: context.l10n.resetPassword,
                  isLoading: state.isResetPasswordLoading,
                  onPressed: _onSubmit,
                );
              },
            )
          else
            CustomButton(label: context.l10n.confirm, onPressed: _onSubmit),
          SizedBox(height: 24.w),
        ],
      ),
    );
  }
}
