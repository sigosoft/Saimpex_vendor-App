import 'dart:async';
import 'dart:io';
import 'dart:ui' show PlatformDispatcher;
import 'package:country_picker/country_picker.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kReleaseMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:get/route_manager.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/app_environment.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:saimpex_vendor/utils/friendly_error_box.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:saimpex_vendor/view/splash/splash.dart';
import 'package:saimpex_vendor/utils/localization_service.dart';
import 'generated/l10n.dart';

// localization.translate('ar');
void main() {
  // Release builds must not write API responses or tokens to the device log.
  runZoned(
    _main,
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) {
        if (!kReleaseMode) parent.print(zone, line);
      },
    ),
  );
}

Future<void> _main() async {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();
  // Which server, and that server's saved session: before any API call.
  await AppEnvironment.init();
  await Firebase.initializeApp();
  await _startCrashlytics();
  await AppEnvironment.resetPushTokenIfSwitched(
    FirebaseMessaging.instance.deleteToken,
  );
  await FlutterLocalization.instance.ensureInitialized();

  if (Platform.isAndroid && (await Permission.notification.isDenied)) {
    await Permission.notification.request();
  }

  // Arabic is the main language (V2_DECISIONS §17); vendors can switch in Settings.
  String? langCode = await getSavedObject("selected_locale") ?? "ar";
  Locale locale = Locale(langCode!);
  LocalizationService.init(langCode);
  // Vendors logged in before this fix never sent their language, so the
  // server may still push in French; tell it once per start.
  LocalizationService.syncToServer();
  try {
    await S.load(locale);
  } catch (_) {}
  // print("locale: "+langCode);
  FlutterLocalization.instance.init(
    mapLocales: [
      const MapLocale(
        'en',
        AppLocale.EN,
        countryCode: 'US',
        fontFamily: 'Font EN',
      ),
      const MapLocale(
        'fr',
        AppLocale.FR,
        countryCode: 'FR',
        fontFamily: 'Font AR',
      ),
      const MapLocale(
        'ar',
        AppLocale.AR,
        countryCode: 'OM',
        fontFamily: 'Font AR',
      ),
    ],
    initLanguageCode: langCode,
  );
  // One language for both stores: flutter_localization keeps its own saved
  // locale, which could stay English while selected_locale was Arabic
  // (test day V-B3). Persist the default so Settings shows it too.
  if (FlutterLocalization.instance.currentLocale?.languageCode != langCode) {
    FlutterLocalization.instance.translate(langCode);
  }
  await savename("selected_locale", langCode);
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(MyApp(initialLocale: locale));
}

/// Uncaught errors are logged (debug console only) instead of killing the
/// app, and a widget that fails to build shows a friendly box with Retry
/// instead of the red/grey error screen. Debug builds keep the red screen.
void _installErrorHandlers() {
  final defaultErrorWidget = ErrorWidget.builder;
  ErrorWidget.builder = (FlutterErrorDetails details) {
    if (kDebugMode) return defaultErrorWidget(details);
    // Test (dev-server) builds also show the technical error for the tester.
    return FriendlyErrorBox(details: details, showTechnical: !ApiConfigs.isLive);
  };
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      FlutterError.presentError(details);
    } else {
      debugPrint('Flutter error: ${details.exceptionAsString()}');
    }
    if (_crashlyticsReady) {
      try {
        // Which screen was open: it shows in the Crashlytics report.
        FirebaseCrashlytics.instance.setCustomKey('route', Get.currentRoute);
      } catch (_) {}
      FirebaseCrashlytics.instance.recordFlutterError(details);
    }
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Uncaught error: $error');
    if (_crashlyticsReady) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    return true;
  };
}

/// Crash reporting (Firebase Crashlytics). The package was a dependency but
/// nothing sent it errors, so no crash was ever reported (test report,
/// 1 Dec 2026). Collection is on in release builds only, so debug crashes
/// on developers' phones do not fill the dashboard.
bool _crashlyticsReady = false;

Future<void> _startCrashlytics() async {
  try {
    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(!kDebugMode);
    _crashlyticsReady = true;
  } catch (e) {
    debugPrint('Crashlytics not started: $e');
  }
}

/// Shown in place of a widget that threw while building (release builds).
/// Retry builds the screen again.
class MyApp extends StatefulWidget {
  final Locale initialLocale;

  const MyApp({required this.initialLocale});

  @override
  State<MyApp> createState() => _MyAppState();
}

mixin AppLocale {
  static const String title = 'title';

  static const Map<String, dynamic> EN = {title: 'Localization'};
  static const Map<String, dynamic> AR = {title: 'الترجمه'};

  static const Map<String, dynamic> FR = {title: 'Localisation'};
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    LocalizationService.init(widget.initialLocale.languageCode);
    FlutterLocalization.instance.onTranslatedLanguage = (loc) {
      if (loc != null) {
        LocalizationService.init(loc.languageCode);
        Get.updateLocale(loc);
        try {
          S.load(loc);
        } catch (_) {}
      }
    };
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: LocalizationService.localeNotifier,
      builder: (context, currentLocale, _) {
        return GetMaterialApp(
          locale: currentLocale,
          fallbackLocale: const Locale('en'),
          localizationsDelegates: [
            S.delegate,
            CountryLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          debugShowCheckedModeBanner: false,
          title: 'Saimpex SA',
          builder: (context, child) {
            return Directionality(
              textDirection: currentLocale.languageCode == 'ar'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              // Arabic text in Cairo (Baloo 2 has no Arabic letters).
              child: currentLocale.languageCode == 'ar'
                  ? Theme(
                      data: Theme.of(context).copyWith(
                        textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
                      ),
                      child: child ?? const SizedBox(),
                    )
                  : child ?? const SizedBox(),
            );
          },
          theme: ThemeData(
            appBarTheme: const AppBarTheme(
              elevation: 0,
              backgroundColor: colorPrimary,
              iconTheme: IconThemeData(color: Colors.white),
            ),
            scaffoldBackgroundColor: Colors.white,
            textTheme: GoogleFonts.baloo2TextTheme(),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: colorPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: const BorderSide(color: Colors.grey),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: const BorderSide(color: Colors.grey),
              ),
            ),
            useMaterial3: true,
          ),
          home: Splash(),
        );
      },
    );
  }
}
