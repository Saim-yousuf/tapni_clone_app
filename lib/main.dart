import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:provider/provider.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:tapni_app/l10n/app_localizations_fallback.dart';
import 'package:tapni_app/providers/auth_provider.dart';
import 'package:tapni_app/providers/connectivity_provider.dart';
import 'package:tapni_app/providers/explore_cart_provider.dart';
import 'package:tapni_app/providers/locale_provider.dart';
import 'package:tapni_app/providers/profile_provider.dart';
import 'package:tapni_app/providers/leads_provider.dart';
import 'package:tapni_app/providers/chat_provider.dart';
import 'package:tapni_app/providers/notification_provider.dart';
import 'package:tapni_app/providers/theme_provider.dart';
import 'package:tapni_app/providers/subscription_provider.dart';
import 'package:tapni_app/providers/invitation_provider.dart';
import 'package:tapni_app/screens/splash_screen.dart';
import 'package:tapni_app/utils/api_endpoint.dart';
import 'package:tapni_app/utils/preference_helper.dart';
import 'package:tapni_app/utils/theme.dart';
import 'package:tapni_app/services/draw_link_service.dart';
import 'package:tapni_app/services/push_notification_service.dart';
import 'package:tapni_app/widgets/offline_banner.dart';
import 'package:tapni_app/utils/webview_web_registrar.dart';

void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // Hold native splash until first frame / route is ready (no white flash).
  // Web has no native splash JS unless `flutter_native_splash:create` was run for web.
  if (!kIsWeb) {
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  } else {
    // webview_flutter needs an explicit web platform implementation.
    // Loaded only via dart.library.html so Android/iOS never compile package:web.
    registerWebViewWebPlatform();
  }
  await SharedPrefHelper.getInstance();
  Api.init();
  if (!kIsWeb) {
    unawaited(DrawLinkService.initialize());
  }
  // Match light theme by default (status + nav 
  // bars).
  AppTheme.applySystemUi(Brightness.light);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => LeadsProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (_) => LocaleProvider()),
        ChangeNotifierProvider(create: (_) => InvitationProvider()),
        ChangeNotifierProvider(create: (_) => ExploreCartProvider()),
        ChangeNotifierProvider(create: (_) => ConnectivityProvider()),
      ],
      child: const TapniApp(),    ),
  );
  // FCM + dart:io Platform are not available on web.
  if (!kIsWeb) {
    unawaited(PushNotificationService.initialize());
  }
}

class TapniApp extends StatelessWidget {
  const TapniApp({Key? key}) : super(key: key);

  /// Effective locale for fonts: explicit app language, else device locale.
  Locale _fontLocale(LocaleProvider localeProvider) {
    return localeProvider.locale ??
        WidgetsBinding.instance.platformDispatcher.locale;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final fontLocale = _fontLocale(localeProvider);
    final brightness =
        themeProvider.isDarkMode ? Brightness.dark : Brightness.light;
    final systemUi = AppTheme.systemUiFor(brightness);

    // Keep Android status + nav bars in sync with app theme (like WhatsApp).
    AppTheme.applySystemUi(brightness);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemUi,
      child: MaterialApp(
        title: 'BarQody - Digital Business Card',
        debugShowCheckedModeBanner: false,
        navigatorKey: PushNotificationService.navigatorKey,
        navigatorObservers: [offlineBannerNavigatorObserver],
        themeMode: themeProvider.themeMode,        theme: AppTheme.lightThemeFor(fontLocale),
        darkTheme: AppTheme.darkThemeFor(fontLocale),
        locale: localeProvider.locale,
        supportedLocales: AppLocalizationSetup.supportedLocales,
        localizationsDelegates: AppLocalizationSetup.localizationsDelegates,
        localeResolutionCallback: AppLocalizationSetup.localeResolutionCallback,
        home: const SplashScreen(),
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.systemUiFor(Theme.of(context).brightness),
          child: OfflineBannerHost(
            // Phone/tablet: resize only (no global scale — avoids soft text + jank).
            // Desktop/wide: autoScale for large canvases only.
            child: ResponsiveWrapper.builder(
              child!,
              maxWidth: double.infinity,
              minWidth: 360,
              defaultScale: false,
              breakpoints: [
                const ResponsiveBreakpoint.resize(480, name: MOBILE),
                const ResponsiveBreakpoint.resize(800, name: TABLET),
                const ResponsiveBreakpoint.resize(1000, name: DESKTOP),
                const ResponsiveBreakpoint.autoScale(1200, name: '4K'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}