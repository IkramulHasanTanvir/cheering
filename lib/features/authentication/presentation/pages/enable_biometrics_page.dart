import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/features/authentication/presentation/widgets/biometric_ui_kind_assets.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/app_auth_title.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_event.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_state.dart';

class EnableBiometricsPage extends StatefulWidget {
  const EnableBiometricsPage({super.key});

  @override
  State<EnableBiometricsPage> createState() => _EnableBiometricsPageState();
}

class _EnableBiometricsPageState extends State<EnableBiometricsPage> {
  @override
  void initState() {
    super.initState();
    context.read<AppRouterNotifier>().consumePendingBiometricOffer();
  }

  void _goToApp() {
    final notifier = context.read<AppRouterNotifier>();
    notifier.clearPendingBiometricOffer();

    final redirect = notifier.pendingRedirect;
    if (redirect != null && redirect.isNotEmpty) {
      notifier.setPendingRedirect(null);
      context.go(redirect);
      return;
    }
    context.go(RoutePaths.foodTab);
  }

  Future<void> _onMaybeLater() async {
    context.read<AuthBloc>().add(const BiometricsDeclined());
    _goToApp();
  }

  @override
  Widget build(BuildContext context) {
    final biometricUi = context.select(
      (AuthBloc bloc) => bloc.state.biometricKind,
    );

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        switch ((state.status, state.action)) {
          case (AuthStatus.failure, AuthAction.enableBiometrics):
            ToastMessageHelper.show(
              state.failure?.localized(context.l10n) ??
                  context.l10n.errorGeneric,
            );
          case (AuthStatus.success, AuthAction.enableBiometrics):
            _goToApp();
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
            title: biometricUi.enableScreenTitle,
            subtitle: context.l10n.optionalEnableForFasterSign,
          ),
        ),
        bodyList: [
          SizedBox(height: 16.w),
          CustomContainer(
            height: 120.r,
            width: 120.r,
            shape: BoxShape.circle,
            child: biometricUi.icon.svg(),
          ),
          SizedBox(height: 24.w),
          BlocBuilder<AuthBloc, AuthState>(
            buildWhen: (prev, curr) =>
                prev.isEnableBiometricsLoading !=
                curr.isEnableBiometricsLoading,
            builder: (context, state) {
              final isLoading = state.isEnableBiometricsLoading;
              return Column(
                children: [
                  CustomButton(
                    label: biometricUi.enableScreenTitle,
                    isLoading: isLoading,
                    onPressed: isLoading
                        ? null
                        : () => context.read<AuthBloc>().add(
                            const EnableBiometricsRequested(),
                          ),
                  ),
                  SizedBox(height: 12.w),
                  CustomButton(
                    bordersColor: context.colors.borderPrimary,
                    backgroundColor: context.colors.background,
                    foregroundColor: context.colors.textPrimary,
                    label: context.l10n.maybeLater,
                    onPressed: isLoading ? null : _onMaybeLater,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
