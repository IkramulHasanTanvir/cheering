import 'dart:async';

import 'package:flutter/material.dart';

import 'package:cheering/app/session/pending_payment_resumer.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/features/payments/payments.dart';

/// Tells the customer when an online payment they left unfinished turned
/// into an order.
class PendingPaymentListener extends StatefulWidget {
  const PendingPaymentListener({
    super.key,
    required this.resumer,
    required this.child,
  });

  final PendingPaymentResumer resumer;
  final Widget child;

  @override
  State<PendingPaymentListener> createState() => _PendingPaymentListenerState();
}

class _PendingPaymentListenerState extends State<PendingPaymentListener> {
  late final StreamSubscription<OnlinePayment> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = widget.resumer.paid.listen(_onPaid);
    if (widget.resumer.takeUnannounced() case final payment?) {
      // Localizations are ready once this frame is built.
      WidgetsBinding.instance.addPostFrameCallback((_) => _onPaid(payment));
    }
  }

  void _onPaid(OnlinePayment payment) {
    if (!mounted) return;
    final order = payment.order;
    final number = order == null
        ? ''
        : order.orderNumber > 0
        ? '#${order.orderNumber}'
        : order.id;
    ToastMessageHelper.show(context.l10n.paymentResumedOrderPlaced(number));
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
