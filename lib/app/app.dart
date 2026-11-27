import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import 'package:cheering/app/session/global_cart_listener.dart';
import 'package:cheering/app/session/pending_payment_listener.dart';
import 'package:cheering/app/session/pending_payment_resumer.dart';
import 'package:cheering/core/di/service_locator.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/l10n/l10n.dart';
import 'package:cheering/core/l10n/locale_cubit.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/app/router/app_router.dart';
import 'package:cheering/core/theme/app_theme.dart';
import 'package:cheering/core/theme/design_size_helper.dart';
import 'package:cheering/core/theme/theme_cubit.dart';
import 'package:cheering/features/address/address.dart';
import 'package:cheering/features/authentication/authentication.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/features/favorites/favorites.dart';
import 'package:cheering/features/profile/profile.dart';

/// Root widget. App-wide blocs are singletons owned by GetIt, so they are
/// provided with [BlocProvider.value] and never closed by the widget tree.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Session flags for widgets (read with context.read), so they never
        // need the service locator.
        // A ChangeNotifier: Provider rejects it in a plain RepositoryProvider.
        // `.value` never disposes it; GetIt owns it.
        ChangeNotifierProvider<AppRouterNotifier>.value(
          value: getIt<AppRouterNotifier>(),
        ),
        RepositoryProvider.value(value: getIt<AuthRepository>()),
        BlocProvider.value(value: getIt<LocaleCubit>()),
        BlocProvider.value(value: getIt<ThemeCubit>()),
        BlocProvider.value(value: getIt<AuthBloc>()),
        BlocProvider.value(value: getIt<ProfileBloc>()),
        BlocProvider.value(value: getIt<CartBloc>()),
        BlocProvider.value(value: getIt<CheckoutBloc>()),
        BlocProvider.value(value: getIt<FavoritesBloc>()),
        BlocProvider.value(
          value: getIt<AddressBloc>()..add(const CurrentLocationRequested()),
        ),
      ],
      child: ScreenUtilInit(
        designSize: DesignSizeHelper.getDesignSize(),
        splitScreenMode: true,
        ensureScreenSize: true,
        builder: (context, child) => BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) => MaterialApp.router(
            scaffoldMessengerKey: ToastMessageHelper.messengerKey,
            debugShowCheckedModeBanner: false,
            title: 'Cheering',
            locale: locale,
            themeMode: ThemeMode.light,
            theme: AppTheme.light(),
            routerConfig: AppRouter.router,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            // App-wide listeners live here, below MaterialApp, so they
            // can read the current language.
            builder: (context, child) => GlobalCartListener(
              child: PendingPaymentListener(
                resumer: getIt<PendingPaymentResumer>(),
                child: MediaQuery(
                  // The design does not support system font scaling yet.
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.noScaling),
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
