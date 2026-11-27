import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/features/authentication/authentication_routes.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/validators.dart';
import 'package:cheering/core/widgets/app_auth_title.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_event.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_state.dart';

class ForgotPage extends StatefulWidget {
  const ForgotPage({super.key});

  @override
  State<ForgotPage> createState() => _ForgotPageState();
}

class _ForgotPageState extends State<ForgotPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
      ForgotPasswordRequested(email: _emailController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        switch ((state.status, state.action)) {
          case (AuthStatus.failure, AuthAction.forgotPassword):
            ToastMessageHelper.show(
              state.failure?.localized(context.l10n) ??
                  context.l10n.errorGeneric,
            );
          case (AuthStatus.success, AuthAction.forgotPassword):
            context.push(
              RoutePaths.otp,
              extra: OtpPageArgs(
                email: _emailController.text.trim(),
                isForgotPassword: true,
              ),
            );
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
            title: context.l10n.forgotPassword,
            subtitle: context.l10n.enterTheEmailAssociatedWith,
          ),
        ),
        bodyList: [
          SizedBox(height: 16.w),
          Form(
            key: _formKey,
            child: AppTextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              labelText: context.l10n.enterYourEmail,
              hintText: 'example@email.com',
              validatorType: ValidatorType.email,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _onSubmit(),
            ),
          ),
          SizedBox(height: 24.w),
          BlocBuilder<AuthBloc, AuthState>(
            buildWhen: (prev, curr) =>
                prev.isForgotPasswordLoading != curr.isForgotPasswordLoading,
            builder: (context, state) {
              return CustomButton(
                label: context.l10n.sendResetCode,
                isLoading: state.isForgotPasswordLoading,
                onPressed: _onSubmit,
              );
            },
          ),
          SizedBox(height: 24.w),
        ],
      ),
    );
  }
}
