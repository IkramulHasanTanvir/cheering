import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/features/authentication/presentation/widgets/biometric_ui_kind_assets.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/utils/validators.dart';
import 'package:cheering/core/widgets/app_auth_title.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/authentication/domain/entities/biometric_ui_kind.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_event.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_state.dart';
import 'package:cheering/features/authentication/presentation/widgets/touch_face_id_sheet.dart';

class EmailPage extends StatefulWidget {
  const EmailPage({super.key});

  @override
  State<EmailPage> createState() => _EmailPageState();
}

class _EmailPageState extends State<EmailPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController(
    text: kDebugMode ? 'lirajef743@94an.com' : '',
  );

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onContinueWithEmail() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim();
    final isSignUp = context.read<AuthBloc>().state.isSignUp;

    if (isSignUp) {
      context.read<AuthBloc>().add(SendOtpRequested(email: email));
    } else {
      context.push(RoutePaths.password, extra: email);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        switch ((state.status, state.action)) {
          case (
            AuthStatus.failure,
            AuthAction.sendOtp || AuthAction.googleLogin,
          ):
            ToastMessageHelper.show(
              state.failure?.localized(context.l10n) ??
                  context.l10n.errorGeneric,
            );
          case (AuthStatus.success, AuthAction.sendOtp):
            context.push(RoutePaths.otp, extra: _emailController.text.trim());
          default:
            break;
        }
      },
      child: SliverScaffold(
        sideContentPadding: 24.w,
        appBar: CustomSliverAppBar(
          backgroundColor: context.colors.background.withValues(alpha: 0.4),
          expandedHeight: 144.w,
          flexibleChild: BlocSelector<AuthBloc, AuthState, bool>(
            selector: (state) => state.isSignUp,
            builder: (context, isSignUp) {
              return AppAuthTitle(
                title: context.l10n.hiWelcomeBack,
                subtitle: isSignUp
                    ? context.l10n.emailSubtitleSignUp
                    : context.l10n.emailSubtitleSignIn,
              );
            },
          ),
        ),
        bodyList: [
          SizedBox(height: 16.w),

          /// Email Input Field (stateless from bloc, zero rebuilds on mode toggle)
          Form(
            key: _formKey,
            child: AppTextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              labelText: context.l10n.enterYourEmail,
              hintText: 'example@email.com',
              validatorType: ValidatorType.email,
            ),
          ),
          SizedBox(height: 12.w),

          /// Primary Action Button
          BlocBuilder<AuthBloc, AuthState>(
            buildWhen: (prev, curr) =>
                prev.isSignUp != curr.isSignUp ||
                prev.isSendOtpLoading != curr.isSendOtpLoading,
            builder: (context, state) {
              return CustomButton(
                label: state.isSignUp
                    ? context.l10n.sendVerificationCode
                    : context.l10n.continueWithEmail,
                isLoading: state.isSignUp && state.isSendOtpLoading,
                onPressed: _onContinueWithEmail,
              );
            },
          ),

          /// Biometric login (sign-in only, after server enrollment)
          BlocSelector<AuthBloc, AuthState, BiometricUiKind?>(
            // Offered only on sign-in, after this device was enrolled.
            selector: (state) => !state.isSignUp && state.canUseBiometricLogin
                ? state.biometricKind
                : null,
            builder: (context, biometricUi) {
              if (biometricUi == null) return const SizedBox.shrink();
              return Padding(
                padding: EdgeInsets.only(top: 12.w),
                child: CustomButton(
                  prefixIcon: biometricUi.icon.svg(),
                  backgroundColor: context.colors.background,
                  foregroundColor: context.colors.textPrimary,
                  bordersColor: context.colors.borderSecondary,
                  label: biometricUi.continueWithLabel,
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const TouchFaceIdSheet(),
                    );
                  },
                ),
              );
            },
          ),

          SizedBox(height: 34.w),
          Row(
            children: [
              Expanded(
                child: Divider(
                  color: context.colors.borderSecondary,
                  thickness: 1.0,
                ),
              ),
              Text(
                context.l10n.or,
                style: context.textTheme.bodyMedium.withColor(
                  context.colors.textTertiary,
                ),
              ),
              Expanded(
                child: Divider(
                  color: context.colors.borderSecondary,
                  thickness: 1.0,
                ),
              ),
            ],
          ),

          SizedBox(height: 34.w),

          /// Google Sign-In Button
          BlocSelector<AuthBloc, AuthState, bool>(
            selector: (state) => state.isGoogleLoading,
            builder: (context, isGoogleLoading) {
              return CustomButton(
                prefixIcon: Assets.icons.google.svg(),
                backgroundColor: context.colors.background,
                foregroundColor: context.colors.textPrimary,
                bordersColor: context.colors.borderSecondary,
                label: context.l10n.continueWithGoogle,
                isLoading: isGoogleLoading,
                onPressed: () {
                  context.read<AuthBloc>().add(const GoogleLoginRequested());
                },
              );
            },
          ),

          SizedBox(height: 28.w),

          /// Switch between Sign In and Sign Up via AuthBloc
          Center(
            child: BlocSelector<AuthBloc, AuthState, bool>(
              selector: (state) => state.isSignUp,
              builder: (context, isSignUp) {
                return GestureDetector(
                  onTap: () {
                    context.read<AuthBloc>().add(const ToggleAuthMode());
                  },
                  child: RichText(
                    text: TextSpan(
                      text: isSignUp
                          ? context.l10n.alreadyHaveAccount
                          : context.l10n.dontHaveAccount,
                      style: context.textTheme.bodyMedium.withColor(
                        context.colors.textSecondary,
                      ),
                      children: [
                        TextSpan(
                          text: isSignUp
                              ? context.l10n.loginButton
                              : context.l10n.registerButton,
                          style: context.textTheme.titleSmall.withColor(
                            context.colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          SizedBox(height: 24.w),
        ],
      ),
    );
  }
}
