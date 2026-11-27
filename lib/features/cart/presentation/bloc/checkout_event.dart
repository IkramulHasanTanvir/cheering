sealed class CheckoutEvent {
  const CheckoutEvent();
}

/// A change that needs a new bill from the server. Only the latest one is
/// kept; older requests in flight are cancelled.
sealed class CheckoutQueryChanged extends CheckoutEvent {
  const CheckoutQueryChanged();
}

/// The user headed to checkout. Starts a fresh checkout (forgetting any
/// previous order) for [addressId], optionally with a [promoCode].
final class CheckoutStarted extends CheckoutQueryChanged {
  const CheckoutStarted(this.addressId, {this.promoCode});

  final String addressId;
  final String? promoCode;
}

final class CheckoutAddressChanged extends CheckoutQueryChanged {
  const CheckoutAddressChanged(this.addressId);

  final String addressId;
}

final class CheckoutPromoCodeApplied extends CheckoutQueryChanged {
  const CheckoutPromoCodeApplied(this.promoCode);

  final String promoCode;
}

final class CheckoutTipChanged extends CheckoutQueryChanged {
  const CheckoutTipChanged(this.tip);

  final double tip;
}

final class CheckoutDeliveryTypeChanged extends CheckoutQueryChanged {
  const CheckoutDeliveryTypeChanged(this.deliveryType);

  final String deliveryType;
}

final class CheckoutPaymentMethodChanged extends CheckoutEvent {
  const CheckoutPaymentMethodChanged(this.paymentMethod);

  final String paymentMethod;
}

/// The user confirmed the order: placed directly for cash, or started as an
/// online payment. Extra submissions while one is running are ignored.
final class CheckoutOrderSubmitted extends CheckoutEvent {
  const CheckoutOrderSubmitted({this.specialInstructions});

  final String? specialInstructions;
}

/// The customer left EPS's payment page, paid or not. Asks the server how
/// the payment went.
final class CheckoutPaymentReturned extends CheckoutEvent {
  const CheckoutPaymentReturned();
}
