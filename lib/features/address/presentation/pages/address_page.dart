import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/features/address/presentation/widgets/pick_location_on_map.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/features/address/domain/entities/address.dart';
import 'package:cheering/features/address/presentation/bloc/address_bloc.dart';
import 'package:cheering/features/address/presentation/bloc/address_event.dart';
import 'package:cheering/features/address/presentation/bloc/address_state.dart';
import 'package:cheering/features/address/presentation/widgets/address_action_buttons.dart';
import 'package:cheering/features/address/presentation/widgets/empty_address_widget.dart';
import 'package:cheering/features/address/presentation/widgets/saved_address_card.dart';

class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  bool get _isLoggedIn => context.read<AppRouterNotifier>().isAuthenticated;

  Future<void> _onTapCurrentLocation() async {
    final picked = await pickLocationOnMap(context);
    if (picked == null || !mounted) return;

    context.read<AddressBloc>().add(CurrentLocationPicked(picked.toAddress()));
  }

  Future<void> _onTapEnterManually([bool focusSearch = false]) async {
    final picked = await pickLocationOnMap(context, focusSearch: focusSearch);
    if (picked == null || !mounted) return;

    if (_isLoggedIn) {
      await context.push<bool>(
        RoutePaths.addAddress,
        extra: picked.toAddress(
          id: '',
          type: AddressType.home,
          isDefault: false,
        ),
      );
    } else {
      context.read<AddressBloc>().add(
        CurrentLocationPicked(picked.toAddress()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddressBloc, AddressState>(
      listenWhen: (prev, curr) =>
          prev.mutationStatus != curr.mutationStatus &&
          curr.mutationStatus == AddressMutationStatus.failure,
      listener: (context, state) {
        ToastMessageHelper.show(
          state.failure?.message ?? 'Something went wrong',
        );
        context.read<AddressBloc>().add(const AddressMutationReset());
      },
      child: SliverScaffold(
        sideContentPadding: 16.w,
        appBar: CustomSliverAppBar(
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(66.w),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8.w, horizontal: 16.w),
              child: CustomTextField(
                onTap: () => _onTapEnterManually(true),
                readOnly: true,
                validatorType: null,
                borderRadius: 99,
                fillColor: context.colors.bgSecondary,
                hintText: context.l10n.searchYourArea,
                prefixIcon: Assets.icons.search.svg(),
              ),
            ),
          ),
          title: context.l10n.myAddress,
        ),
        bodyList: [
          SizedBox(height: 20.w),
          AddressActionButtons(
            onTapCurrentLocation: _onTapCurrentLocation,
            onTapEnterManually: _onTapEnterManually,
          ),
          SizedBox(height: 28.w),
          BlocBuilder<AddressBloc, AddressState>(
            buildWhen: (prev, curr) =>
                prev.addresses != curr.addresses ||
                prev.currentLocationAddress != curr.currentLocationAddress ||
                prev.activeDefaultId != curr.activeDefaultId ||
                prev.isLoading != curr.isLoading ||
                prev.isFetchingLocation != curr.isFetchingLocation,
            builder: (context, state) {
              final addresses = state.displayAddresses;
              if (addresses.isEmpty) {
                return state.isLoading || state.isFetchingLocation
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 48.w),
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    : const EmptyAddressWidget();
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.savedAddress,
                    style: context.textTheme.titleMedium,
                  ),
                  SizedBox(height: 16.w),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: addresses.length,
                    separatorBuilder: (context, index) =>
                        SizedBox(height: 12.w),
                    itemBuilder: (context, index) {
                      return CustomItemAnimator(
                        delayBase: const Duration(milliseconds: 100),
                        animationType: CustomItemAnimationType.slide,
                        index: index,
                        child: SavedAddressCard(
                          address: addresses[index],
                          isActive:
                              addresses[index].id == state.activeDefaultId,
                          onSetDefault: () {
                            if (addresses[index].isCurrentLocation &&
                                _isLoggedIn) {
                              final addressToPass = addresses[index].copyWith(
                                id: '',
                                type: AddressType.home,
                                isDefault: false,
                              );
                              context.push<bool>(
                                RoutePaths.addAddress,
                                extra: addressToPass,
                              );
                            } else {
                              context.read<AddressBloc>().add(
                                ActiveAddressSelected(addresses[index].id),
                              );
                              if (context.canPop()) context.pop();
                            }
                          },
                        ),
                      );
                    },
                  ),
                  SizedBox(height: 104.w),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
