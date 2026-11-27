import 'package:cheering/core/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/features/cart/cart.dart';

/// Shows cart errors as a toast, wherever the cart was changed from.
class GlobalCartListener extends StatelessWidget {
  const GlobalCartListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartBloc, CartState>(
      listenWhen: (previous, current) =>
          current.failure != null && current.failure != previous.failure,
      listener: (context, state) =>
          ToastMessageHelper.show(state.failure!.localized(context.l10n)),
      child: child,
    );
  }
}
