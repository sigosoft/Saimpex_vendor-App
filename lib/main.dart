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
  await Firebase.initializeApp();
  await _startCrashlytics();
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
    return const _FriendlyErrorBox();
  };
  FlutterError.onError = (FlutterErrorDetails details) {
    if (kDebugMode) {
      FlutterError.presentError(details);
    } else {
      debugPrint('Flutter error: ${details.exceptionAsString()}');
    }
    if (_crashlyticsReady) {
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
class _FriendlyErrorBox extends StatelessWidget {
  const _FriendlyErrorBox();

  static void _rebuild(Element element) {
    element.markNeedsBuild();
    element.visitChildren(_rebuild);
  }

  @override
  Widget build(BuildContext context) {
    final rtl = LocalizationService.currentLanguageCode == 'ar';
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: ClipRect(
        child: Material(
          color: Colors.white,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline_rounded,
                      size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    S.current.errorScreenFailed,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () {
                      // Rebuilding the same broken screen throws the same error
                      // again, so the vendor had to close and reopen the app.
                      // Go back to the start screen instead: it opens Home, or
                      // Login when signed out.
                      try {
                        Get.offAll(() => Splash());
                        return;
                      } catch (_) {}
                      final root = WidgetsBinding.instance.rootElement;
                      if (root != null) _rebuild(root);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 10),
                      decoration: BoxDecoration(
                        color: colorPrimary,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        S.current.retry,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
