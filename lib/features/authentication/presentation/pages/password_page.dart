import 'package:cheering/core/theme/app_text_theme.dart';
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

class PasswordPage extends StatefulWidget {
  const PasswordPage({super.key, required this.email});
  final String email;

  @override
  State<PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends State<PasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
      LoginRequested(email: widget.email, password: _passwordController.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        switch ((state.status, state.action)) {
          case (AuthStatus.failure, AuthAction.login):
            ToastMessageHelper.show(
              state.failure?.message ??
                  'Login failed. Please check your credentials.',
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
            title: context.l10n.hiWelcomeBack,
            subtitle: context.l10n.enterYourPasswordFor(widget.email),
          ),
        ),
        bodyList: [
          SizedBox(height: 16.w),
          Form(
            key: _formKey,
            child: CustomTextField.password(
              controller: _passwordController,
              labelText: context.l10n.passwordLabel,
              hintText: context.l10n.enterYourPassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _onLogin(),
            ),
          ),
          SizedBox(height: 12.w),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push(RoutePaths.forgotPassword),
            child: Text(
              context.l10n.forgotPassword2,
              style: context.textTheme.bodyMedium.withColor(
                context.colors.textSecondary,
              ),
            ),
          ),
          SizedBox(height: 24.w),
          BlocBuilder<AuthBloc, AuthState>(
            buildWhen: (prev, curr) =>
                prev.isLoginLoading != curr.isLoginLoading,
            builder: (context, state) {
              return CustomButton(
                label: context.l10n.loginWithPassword,
                isLoading: state.isLoginLoading,
                onPressed: _onLogin,
              );
            },
          ),
          SizedBox(height: 24.w),
        ],
      ),
    );
  }
}
