import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/address/presentation/bloc/address_bloc.dart';
import 'package:cheering/features/address/presentation/bloc/address_event.dart';
import 'package:cheering/features/address/presentation/widgets/address_options_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/features/address/domain/entities/address.dart';

class SavedAddressCard extends StatelessWidget {
  const SavedAddressCard({
    super.key,
    required this.address,
    required this.isActive,
    this.onSetDefault,
  });

  final Address address;
  final bool isActive;
  final VoidCallback? onSetDefault;

  bool get _isCurrentLocation => address.isCurrentLocation;

  String _displayTitle(BuildContext context) => _isCurrentLocation
      ? context.l10n.currentLocation
      : address.type.name.toUpperCase();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onSetDefault?.call();
        if (!_isCurrentLocation && !isActive) {
          context.read<AddressBloc>().add(DefaultAddressChanged(address.id));
        }
      },
      child: CustomContainer(
        color: context.colors.background,
        bordersColor: context.colors.borderTertiary,
        radiusAll: 16.r,
        paddingVertical: 12.w,
        paddingHorizontal: 16.w,
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: context.colors.black.withValues(alpha: 0.04),
                  blurRadius: 7,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomContainer(
              alignment: Alignment.center,
              width: 24.r,
              height: 24.r,
              shape: BoxShape.circle,
              bordersColor: isActive
                  ? context.colors.primary
                  : context.colors.bgTertiary,
              borderWidth: isActive ? 2.r : 1.6.r,
              child: isActive
                  ? CustomContainer(
                      height: 14.r,
                      width: 14.r,
                      shape: BoxShape.circle,
                      color: context.colors.primary,
                    )
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _displayTitle(context),
                          style: context.textTheme.titleMedium.medium,
                        ),
                      ),
                      if (address.isDefault && !_isCurrentLocation) ...[
                        SizedBox(width: 8.w),
                        CustomContainer(
                          paddingHorizontal: 12.w,
                          paddingVertical: 2.w,
                          color: context.colors.primary.withValues(alpha: 0.1),
                          radiusAll: 36.r,
                          child: Text(
                            context.l10n.defaultLabel,
                            style: context.textTheme.labelMedium.withColor(
                              context.colors.primary,
                            ),
                          ),
                        ),
                      ],
                      if (_isCurrentLocation) ...[
                        SizedBox(width: 8.w),
                        CustomContainer(
                          paddingHorizontal: 12.w,
                          paddingVertical: 2.w,
                          color: context.colors.warning.withValues(alpha: 0.15),
                          radiusAll: 36.r,
                          child: Text(
                            context.l10n.tapToSave,
                            style: context.textTheme.labelMedium.withColor(
                              context.colors.warning,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 6.w),
                  Text(
                    address.formattedAddress,
                    style: context.textTheme.bodyMedium.withColor(
                      context.colors.textTertiary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (!_isCurrentLocation) ...[
              SizedBox(width: 8.w),
              GestureDetector(
                onTapDown: (details) =>
                    _showAddressMenu(context, details.globalPosition),
                child: CustomContainer(
                  radiusAll: 12.r,
                  paddingAll: 10.r,
                  color: context.colors.bgSecondary,
                  child: Icon(
                    Icons.more_horiz,
                    size: 20.r,
                    color: context.colors.iconPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showAddressMenu(BuildContext context, Offset position) async {
    final action = await showAddressOptionsMenu(
      context: context,
      position: position,
      isDefault: address.isDefault,
    );

    if (action == null || !context.mounted) return;

    final bloc = context.read<AddressBloc>();

    switch (action) {
      case AddressMenuAction.edit:
        await context.push<bool>(RoutePaths.addAddress, extra: address);
      case AddressMenuAction.setDefault:
        onSetDefault?.call();
        bloc.add(DefaultAddressChanged(address.id));
      case AddressMenuAction.delete:
        if (address.isDefault) {
          ToastMessageHelper.show(context.l10n.setAnotherAddressAsDefault);
          return;
        }
        bloc.add(AddressDeleted(address.id));
    }
  }
}
