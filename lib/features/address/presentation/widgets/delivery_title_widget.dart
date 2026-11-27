import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/theme/app_theme_colors.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/custom_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cheering/features/address/presentation/bloc/address_bloc.dart';
import 'package:cheering/features/address/presentation/bloc/address_state.dart';

class DeliveryTitleWidget extends StatelessWidget {
  const DeliveryTitleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _CircleIconButton(
          icon: Assets.icons.foodLocation.svg(),
          backgroundColor: context.colors.white.withValues(alpha: 0.15),
          onTap: () {
            context.push(RoutePaths.address);
          },
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.deliveryTo,
                style: context.textTheme.labelMedium.withColor(
                  context.colors.white.withValues(alpha: 0.8),
                ),
              ),
              BlocSelector<AddressBloc, AddressState, String>(
                selector: (state) =>
                    state.activeAddress?.formattedAddress ??
                    context.l10n.gettingLocation,
                builder: (context, addressText) {
                  return Padding(
                    padding: EdgeInsets.only(top: 2.w),
                    child: Text(
                      addressText,
                      style: context.textTheme.labelMedium.withColor(
                        context.colors.white.withValues(alpha: 0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        _CircleIconButton(
          icon: Assets.icons.foodLove.svg(),
          backgroundColor: context.colors.white.withValues(alpha: 0.15),
          onTap: () {
            context.push(RoutePaths.favorites);
          },
        ),
        SizedBox(width: 12.w),
        _CircleIconButton(
          icon: Assets.icons.cart.svg(),
          backgroundColor: context.colors.white,
          onTap: () {
            context.push(RoutePaths.cart);
          },
        ),
      ],
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.backgroundColor,
    required this.onTap,
  });

  final Widget icon;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      onTap: onTap,
      shape: BoxShape.circle,
      width: 44.r,
      height: 44.r,
      color: backgroundColor,
      boxShadow: [
        BoxShadow(
          offset: const Offset(-2, 2),
          blurRadius: 16,
          color: context.colors.black.withValues(alpha: 0.04),
        ),
      ],
      alignment: Alignment.center,
      child: icon,
    );
  }
}
