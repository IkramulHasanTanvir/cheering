import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/widgets/app_auth_title.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_event.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_state.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({
    super.key,
    required this.email,
    required this.otp,
    required this.password,
  });
  final String email;
  final String otp;
  final String password;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    context.read<AuthBloc>().add(
      VerifyOtpRequested(
        email: widget.email,
        code: widget.otp,
        password: widget.password,
        fullName: _nameController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        switch ((state.status, state.action)) {
          case (AuthStatus.failure, AuthAction.verifyOtp):
            ToastMessageHelper.show(
              state.failure?.message ??
                  'Account verification failed. Please try again.',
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
            title: context.l10n.tellUsAboutYou,
            subtitle: context.l10n.enterYourNameToFinish,
          ),
        ),
        bodyList: [
          SizedBox(height: 16.w),
          Form(
            key: _formKey,
            child: CustomTextField(
              controller: _nameController,
              labelText: context.l10n.yourName,
              hintText: 'e.g. Tanvir Hridoy',
              textInputAction: TextInputAction.done,
            ),
          ),
          SizedBox(height: 24.w),
          BlocBuilder<AuthBloc, AuthState>(
            buildWhen: (prev, curr) =>
                prev.isVerifyOtpLoading != curr.isVerifyOtpLoading,
            builder: (context, state) {
              return CustomButton(
                label: context.l10n.confirm,
                isLoading: state.isVerifyOtpLoading,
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
