import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/profile/presentation/widgets/profile_empty_widget.dart';
import 'package:cheering/features/authentication/authentication.dart';
import 'package:cheering/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cheering/features/profile/presentation/bloc/profile_state.dart';
import 'package:cheering/features/profile/presentation/widgets/profile_header_card.dart';
import 'package:cheering/features/profile/presentation/widgets/profile_header_shimmer.dart';
import 'package:cheering/features/profile/presentation/widgets/profile_menu_tile.dart';
import 'package:cheering/features/profile/presentation/widgets/profile_menu_content.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.failure &&
            state.action == AuthAction.logout) {
          ToastMessageHelper.show(
            state.failure?.message ??
                'Logout failed. You have been logged out locally.',
          );
        }
      },
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, profileState) {
          final isAuthenticated = profileState.hasUser;
          return SliverScaffold(
            sideContentPadding: 16.w,
            appBar: CustomSliverAppBar(
              showLeading: false,
              expandedHeight: isAuthenticated ? 0 : 414.w,
              title: context.l10n.profile,
              flexibleChild: isAuthenticated
                  ? null
                  : const ProfileEmptyWidget(),
            ),
            bodyList: [
              if (isAuthenticated) ...[
                SizedBox(height: 16.w),
                profileState.isLoadProfileLoading
                    ? const ProfileHeaderShimmer()
                    : ProfileHeaderCard(user: profileState.user),
              ],

              SizedBox(height: 20.w),

              ProfileMenuContent(
                title: context.l10n.myAccount,
                list: [
                  ProfileMenuTile(
                    title: context.l10n.editProfile,
                    icon: Assets.icons.profile.svg(),
                    isLocked: isAuthenticated,
                    onTap: () => context.push(RoutePaths.accountSettings),
                  ),
                  ProfileMenuTile(
                    title: context.l10n.address,
                    icon: Assets.icons.profileAddress.svg(),
                    isLocked: isAuthenticated,
                    isBorder: false,
                    onTap: () => context.push(RoutePaths.address),
                  ),
                ],
              ),

              SizedBox(height: 20.w),

              // ── Support ──
              ProfileMenuContent(
                title: context.l10n.support,
                list: [
                  ProfileMenuTile(
                    title: context.l10n.helpCenter,
                    icon: Assets.icons.profileHelp.svg(),
                    onTap: () {
                      context.push(RoutePaths.helpCenter);
                    },
                    isLocked: true,
                  ),
                  ProfileMenuTile(
                    title: context.l10n.aboutUs2,
                    icon: Assets.icons.profileAbout.svg(),
                    onTap: () {
                      context.push(RoutePaths.aboutAs);
                    },
                    isLocked: true,
                    isBorder: false,
                  ),
                ],
              ),

              // ── Logout (only when authenticated) ──
              if (isAuthenticated) ...[
                SizedBox(height: 20.w),
                ProfileMenuTile(
                  bgColor: context.colors.bgErrorPrimary.withValues(alpha: 0.1),
                  title: context.l10n.logout,
                  textColor: context.colors.bgErrorSecondary,
                  icon: Assets.icons.profileLogout.svg(),
                  onTap: () => _showLogoutDialog(context),
                  isBorder: false,
                  isTrailing: false,
                ),
              ],

              SizedBox(height: 124.w),
            ],
          );
        },
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => CustomDialog(
        icon: Assets.icons.logoutPop.svg(),
        title: context.l10n.areYouSureWantTo,
        description: context.l10n.youWillNeedToLogin,
        buttonLabel: 'Logout',
        buttonBgColor: dialogContext.colors.bgErrorPrimary.withValues(
          alpha: 0.10,
        ),
        buttonLabelColor: dialogContext.colors.bgErrorSecondary,
        onTapButton: () {
          Navigator.of(dialogContext).pop();
          context.read<AuthBloc>().add(const LogoutRequested());
        },
      ),
    );
  }
}
