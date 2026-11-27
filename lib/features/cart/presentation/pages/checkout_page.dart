import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/address/address.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_state.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_bloc.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_event.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_state.dart';
import 'package:cheering/features/cart/presentation/widgets/bill_details_card.dart';
import 'package:cheering/features/cart/presentation/widgets/cart_bottom_bar_widget.dart';
import 'package:cheering/features/cart/presentation/widgets/delivery_or_tip_section.dart';
import 'package:cheering/features/cart/presentation/widgets/online_payment_notice.dart';
import 'package:cheering/features/cart/presentation/widgets/payment_methods_card.dart';
import 'package:cheering/features/payments/payments.dart';
import 'package:cheering/features/profile/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  @override
  void initState() {
    super.initState();
    // Normally the cart's checkout button already started the checkout; this
    // covers arriving here directly.
    final addressId = context.read<AddressBloc>().state.activeDefaultId;
    final checkout = context.read<CheckoutBloc>();
    if (addressId != null && checkout.state.query == null) {
      checkout.add(CheckoutStarted(addressId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AddressBloc, AddressState>(
      listenWhen: (previous, current) =>
          previous.activeDefaultId != current.activeDefaultId,
      listener: (context, state) {
        if (state.activeDefaultId case final addressId?) {
          context.read<CheckoutBloc>().add(CheckoutAddressChanged(addressId));
        }
      },
      child: BlocBuilder<CheckoutBloc, CheckoutState>(
        builder: (context, state) {
          final needsPhone = state.paysOnline && !_hasPhone(context);
          return SliverScaffold(
            isNavWrap: false,
            backgroundColor: context.colors.bgSecondary,
            appBar: CustomSliverAppBar(
              backgroundColor: context.colors.bgSecondary,
              title: context.l10n.checkout,
            ),
            bottomNavigationBar: CartBottomBarWidget(
              errorText:
                  state.loadFailure?.localized(context.l10n) ??
                  (needsPhone ? context.l10n.addPhoneToPayOnline : null),
              totalPrice: state.summary?.grandTotal ?? 0,
              buttonText: context.l10n.placeOrder,
              onPressed: () {
                context.pushReplacement(RoutePaths.placingOrder);
              },
            ),
            bodyList: [
              SizedBox(height: 16.w),
              BlocBuilder<AddressBloc, AddressState>(
                builder: (context, addressState) {
                  return AddAddressLocationCard(
                    color: context.colors.white,
                    address: addressState.activeAddress,
                    onChangeTap: () {
                      context.push(RoutePaths.address);
                    },
                  ).horizontal(16.w);
                },
              ),
              SizedBox(height: 20.w),

              Padding(
                padding: EdgeInsets.only(left: 16.w),
                child: Text(
                  context.l10n.paymentMethod,
                  style: context.textTheme.titleMedium,
                ),
              ),
              SizedBox(height: 12.w),
              PaymentMethodsCard(
                selectedValue: state.paymentMethod,
                onChanged: (value) => context.read<CheckoutBloc>().add(
                  CheckoutPaymentMethodChanged(value),
                ),
              ),
              SizedBox(height: 12.w),
              if (needsPhone) ...[
                const OnlinePaymentPhoneNotice(),
                SizedBox(height: 12.w),
              ],
              const EpsBanner(),
              SizedBox(height: 20.w),
              DeliveryOrTipSection(
                deliveryOptions: state.summary?.deliveryOptions ?? [],
                selectedTip: state.query?.tip ?? 0.0,
                onTipSelected: (tip) {
                  context.read<CheckoutBloc>().add(CheckoutTipChanged(tip));
                },
                selectedDeliveryType:
                    state.query?.deliveryType ?? state.summary?.deliveryType,
                onDeliveryOptionSelected: (option) {
                  context.read<CheckoutBloc>().add(
                    CheckoutDeliveryTypeChanged(option.type),
                  );
                },
              ),
              SizedBox(height: 20.w),
              BlocBuilder<CartBloc, CartState>(
                builder: (context, cartState) {
                  return BillDetailsCard(
                    itemTotal: state.summary?.itemTotal ?? 0,
                    itemCount: cartState.cart?.itemCount ?? 0,
                    minOrderAmount: cartState.cart?.minOrderAmount ?? 0,
                    deliveryFee: state.summary?.deliveryFee,
                    deliveryDiscount: state.summary?.deliveryDiscount,
                    priorityFee: state.summary?.priorityFee,
                    platformFee: state.summary?.platformFee,
                    discount: state.summary?.discount,
                    tip: state.summary?.tip,
                    grandTotal: state.summary?.grandTotal,
                  );
                },
              ),
              SizedBox(height: 204.w),
            ],
          );
        },
      ),
    );
  }

  /// Online payment needs a phone: the delivery address's, or the account's.
  bool _hasPhone(BuildContext context) {
    bool present(String? phone) => phone != null && phone.trim().isNotEmpty;
    return present(
          context.watch<AddressBloc>().state.activeAddress?.contactPhone,
        ) ||
        present(context.watch<ProfileBloc>().state.user?.phone);
  }
}
