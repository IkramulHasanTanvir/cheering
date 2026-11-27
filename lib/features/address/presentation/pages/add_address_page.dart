import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/utils/validators.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:cheering/features/address/presentation/widgets/pick_location_on_map.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/features/address/domain/entities/address.dart';
import 'package:cheering/features/address/presentation/bloc/address_bloc.dart';
import 'package:cheering/features/address/presentation/bloc/address_event.dart';
import 'package:cheering/features/address/presentation/bloc/address_form_cubit.dart';
import 'package:cheering/features/address/presentation/bloc/address_state.dart';
import 'package:cheering/features/address/presentation/widgets/add_address_location_card.dart';
import 'package:cheering/features/address/presentation/widgets/save_as_type_selector.dart';

class AddAddressPage extends StatefulWidget {
  const AddAddressPage({super.key, required this.args});

  final Address args;

  @override
  State<AddAddressPage> createState() => _AddAddressPageState();
}

class _AddAddressPageState extends State<AddAddressPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _houseController;
  late final TextEditingController _areaController;
  late final TextEditingController _landmarkController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final edit = widget.args;

    _houseController = TextEditingController(text: edit.apartment);
    _areaController = TextEditingController(text: _areaTextOf(edit));
    _landmarkController = TextEditingController(text: edit.landmark ?? '');
    _phoneController = TextEditingController(text: edit.contactPhone ?? '');
  }

  @override
  void dispose() {
    _houseController.dispose();
    _areaController.dispose();
    _landmarkController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  static String _areaTextOf(Address address) {
    return [
      address.streetAddress,
      address.city,
    ].where((e) => e != null && e.isNotEmpty).join(', ');
  }

  Future<void> _changeLocation() async {
    final picked = await pickLocationOnMap(context);
    if (picked == null || !mounted) return;

    final updatedLocation = picked.toAddress();
    context.read<AddressFormCubit>().setLocation(updatedLocation);

    final newAreaText = _areaTextOf(updatedLocation);
    if (newAreaText.isNotEmpty) {
      _areaController.text = newAreaText;
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final form = context.read<AddressFormCubit>().state;
    final params = AddressDraft(
      type: form.type,
      apartment: _houseController.text.trim(),
      streetAddress: _areaController.text.trim(),
      landmark: _landmarkController.text.trim(),
      contactPhone: _phoneController.text.trim(),
      latitude: form.location.latitude,
      longitude: form.location.longitude,
    );

    context.read<AddressBloc>().add(
      AddressSaved(
        draft: params,
        addressId: widget.args.id.isNotEmpty ? widget.args.id : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddressBloc, AddressState>(
      listenWhen: (prev, curr) => prev.mutationStatus != curr.mutationStatus,
      listener: (context, state) {
        switch (state.mutationStatus) {
          case AddressMutationStatus.success:
            context.read<AddressBloc>().add(const AddressMutationReset());
            context.pop(true);
          case AddressMutationStatus.failure:
            ToastMessageHelper.show(
              state.failure?.localized(context.l10n) ??
                  context.l10n.errorGeneric,
            );
            context.read<AddressBloc>().add(const AddressMutationReset());
          case AddressMutationStatus.initial:
          case AddressMutationStatus.loading:
            break;
        }
      },
      child: SliverScaffold(
        sideContentPadding: 16.w,
        appBar: CustomSliverAppBar(title: context.l10n.addAddress),
        bodyList: [
          SizedBox(height: 8.w),
          BlocSelector<AddressFormCubit, AddressFormState, Address>(
            selector: (state) => state.location,
            builder: (context, location) => AddAddressLocationCard(
              address: location,
              onChangeTap: _changeLocation,
            ),
          ),
          SizedBox(height: 24.w),
          BlocSelector<AddressFormCubit, AddressFormState, AddressType>(
            selector: (state) => state.type,
            builder: (context, type) => SaveAsTypeSelector(
              selected: type,
              onChanged: (value) =>
                  context.read<AddressFormCubit>().setType(value),
            ),
          ),
          SizedBox(height: 24.w),
          Form(
            key: _formKey,
            child: Column(
              children: [
                AppTextField(
                  labelText: context.l10n.houseRoadBlock,
                  hintText: 'House 12, Road 8',
                  controller: _houseController,
                ),
                SizedBox(height: 12.w),
                AppTextField(
                  onTap: _changeLocation,
                  readOnly: true,
                  labelText: context.l10n.area,
                  hintText: context.l10n.typeYouLocation,
                  controller: _areaController,
                ),
                SizedBox(height: 12.w),
                AppTextField(
                  labelText: context.l10n.landmarkHelpsTheRiderFind,
                  hintText: 'Near City Bank, Blue gate',
                  controller: _landmarkController,
                  validatorType: null,
                ),
                SizedBox(height: 12.w),
                AppTextField(
                  labelText: context.l10n.phoneNumber,
                  hintText: '01************',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validatorType: ValidatorType.phone,
                  prefixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('+88', style: context.textTheme.labelLarge),
                      Container(
                        width: 1,
                        height: 20.w,
                        margin: EdgeInsets.only(left: 8.w),
                        color: context.colors.textPlaceholder,
                      ),
                    ],
                  ),
                  prefixIconConstraints: BoxConstraints(minWidth: 60.w),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.w),
        ],
        bottomNavigationBar: BlocSelector<AddressBloc, AddressState, bool>(
          selector: (state) => state.isSaving,
          builder: (context, isSaving) => CustomButton(
            text: context.l10n.saveAddress,
            isLoading: isSaving,
            onPressed: isSaving ? null : _save,
          ),
        ),
      ),
    );
  }
}
