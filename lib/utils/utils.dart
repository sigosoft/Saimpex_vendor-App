import 'package:saimpex_vendor/resources/fonts.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'widgets/app_loader.dart';
import 'localization_service.dart';
import '../generated/l10n.dart';
import 'app_error.dart';

// friendlyError / serverMessage wherever showToast is available.
export 'app_error.dart' show friendlyError, serverMessage, kUnauthorizedError;

String getCurrencySymbol() {
  return "MRU ";
}

savename(String key, value) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, json.encode(value));
  } catch (e) {
    throw e;
  }
}

getSavedObject(String key) async {
  final prefs = await SharedPreferences.getInstance();
  var data = prefs.getString(key);
  return data != null ? json.decode(data) : null;
}

/// Clears the session but keeps the chosen language. A plain clear() on
/// logout dropped it, so the next login came back in English and Settings
/// highlighted English while the app was Arabic (test day V-B3).
/// The printer's paper size stays too: it belongs to the device, not the login.
Future<void> clearPrefsKeepLanguage(SharedPreferences prefs) async {
  final lang = prefs.getString('selected_locale');
  final translator = prefs.getString('translator_locale_key');
  final paper = prefs.getString('printerPaperMm');
  // `env_` keys: the server choice and the other environments' sessions.
  final environment = {
    for (final key in prefs.getKeys().where((k) => k.startsWith('env_')))
      key: prefs.get(key),
  };
  await prefs.clear();
  for (final entry in environment.entries) {
    final value = entry.value;
    if (value is bool) await prefs.setBool(entry.key, value);
    if (value is String) await prefs.setString(entry.key, value);
  }
  if (paper != null) await prefs.setString('printerPaperMm', paper);
  if (lang != null) await prefs.setString('selected_locale', lang);
  if (translator != null) {
    await prefs.setString('translator_locale_key', translator);
  }
}

bool get isInDebugMode {
  bool inDebugMode = false;
  assert(inDebugMode = true);
  return inDebugMode;
}

removename(String key) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  } catch (e) {
    throw e;
  }
}

showErrorMessage(error) {
  if (isInDebugMode) {
    debugPrint("Error is :$error");
  }
  if (!error.toString().contains("setState()")) {
    if (error is DioException) {
      Fluttertoast.showToast(
        msg: friendlyError(error),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    } else {
      Fluttertoast.showToast(
        msg: friendlyError(error),
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.black,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    }
  }
}

void showToast(BuildContext context, String message) {
  FocusScope.of(context).requestFocus(FocusNode());
  final overlay = Overlay.of(context);

  // Always at the bottom, above the system navigation bar. The keyboard is
  // closed above, so lifting the toast by the keyboard height left it
  // floating mid-screen once the keyboard was gone (login, 23 Nov).
  final double bottomPadding =
      50.0 + MediaQuery.of(context).viewPadding.bottom;

  final overlayEntry = OverlayEntry(
    builder: (context) => Positioned(
      bottom: bottomPadding, // Adjust the position of the toast
      left: MediaQuery.of(context).size.width * 0.1, // Center horizontally
      right: MediaQuery.of(context).size.width * 0.1, // Center horizontally
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.7),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Image.asset(
                  'lib/assets/images/logo.png', // Replace with your image path
                  width: 24,
                  height: 24,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: appFont('Rubik', 
                    textStyle: Theme.of(context).textTheme.displayLarge,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    fontStyle: FontStyle.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  overlay.insert(overlayEntry);

  // Remove the toast after 3 seconds
  Future.delayed(Duration(seconds: 3), () {
    overlayEntry.remove();
  });
}

void navigateTo(double lat, double lng) async {
  if (Platform.isIOS) {
    var uri = Uri.parse("http://maps.apple.app/q=$lat,$lng&mode=d");
    if (await canLaunch(uri.toString())) {
      await launch(uri.toString());
    } else {
      throw 'Could not launch ${uri.toString()}';
    }
  } else {
    var uri = Uri.parse("google.navigation:q=$lat,$lng&mode=d");
    if (await canLaunch(uri.toString())) {
      await launch(uri.toString());
    } else {
      throw 'Could not launch ${uri.toString()}';
    }
  }
}

bool emailValid(String email) {
  return true;
}

Future<bool> checkNetwork() async {
  var connectivityResult = await Connectivity().checkConnectivity();

  if (connectivityResult == ConnectivityResult.mobile) {
    debugPrint('Connected to mobile network');
    return true;
  } else if (connectivityResult == ConnectivityResult.wifi) {
    debugPrint('Connected to WiFi');
    return true;
  } else {
    debugPrint('No internet connection');
    return false;
  }
}

extension EmailValidator on String {
  bool isValidEmail() {
    return true;
  }
}

extension PasswordValidator on String {
  bool isValidPassword() {
    return true;
  }
}

void showLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return const AppLoader();
    },
  );
}

void showImageUploadLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return const PixelRevealLoader();
    },
  );
}

void printFormData(FormData formData) {
  debugPrint("FormData (fields):");
  if (formData.fields.isEmpty) {
    debugPrint("  <no fields>");
  } else {
    for (final entry in formData.fields) {
      debugPrint("  ${entry.key}: ${entry.value}");
    }
  }

  // If FormData contains files, print their key + filename.
  if (formData.files.isNotEmpty) {
    debugPrint("FormData (files):");
    for (final entry in formData.files) {
      // MultipartFile.filename is the best stable identifier.
      debugPrint("  ${entry.key}: ${entry.value.filename}");
    }
  }
}

int versionToCode(String? version) {
  if (version == null || version.isEmpty) return 0;
  final parts = version.split('.');
  int major = 0;
  int minor = 0;
  int patch = 0;

  if (parts.isNotEmpty) major = int.tryParse(parts[0]) ?? 0;
  if (parts.length > 1) minor = int.tryParse(parts[1]) ?? 0;
  if (parts.length > 2) patch = int.tryParse(parts[2]) ?? 0;

  return major * 10000 + minor * 100 + patch;
}

String convertToAmPm(String time24) {
  try {
    // Parse the "23:00:00" format
    final parsedTime = DateFormat("HH:mm").parse(time24);

    // Convert to "11 PM"
    return DateFormat("h a").format(parsedTime);
  } catch (e) {
    return time24; // fallback
  }
}

/// Converts duration value like "00:00:15" (HH:mm:ss) or "15" to "15 minutes".
String formatDurationToMinutes(String? value) {
  if (value == null || value.trim().isEmpty) return S.current.durationMinutes(0);
  final trimmed = value.trim();
  final parts = trimmed.split(':');
  if (parts.length >= 3) {
    final h = int.tryParse(parts[0].trim()) ?? 0;
    final m = int.tryParse(parts[1].trim()) ?? 0;
    final s = int.tryParse(parts[2].trim()) ?? 0;
    final totalMinutes = (h == 0 && m == 0) ? s : (h * 60 + m + s / 60).round();
    return S.current.durationMinutes(totalMinutes);
  }
  if (parts.length == 2) {
    final m = int.tryParse(parts[0].trim()) ?? 0;
    final s = int.tryParse(parts[1].trim()) ?? 0;
    final totalMinutes = (m + s / 60).round();
    return S.current.durationMinutes(totalMinutes);
  }
  final n = int.tryParse(trimmed);
  if (n != null) return S.current.durationMinutes(n);
  return trimmed;
}

/// Formats order placed_at (ISO or DateTime) for display.
/// Returns "Feb 07, 2026 10:45 AM" or "Today, 10:45 AM" when same day.
String formatOrderPlacedAt(DateTime? dateTime) {
  if (dateTime == null) return '';
  dateTime = toMauritaniaTime(dateTime);
  final now = mauritaniaNow();
  final isToday =
      dateTime.year == now.year &&
      dateTime.month == now.month &&
      dateTime.day == now.day;
  if (isToday) {
    return '${S.current.today}, ${appDateFormat('hh:mm a').format(dateTime)}';
  }
  return appDateFormat('MMM dd, yyyy hh:mm a').format(dateTime);
}

/// [formatOrderPlacedAt] from a raw server string (placed_at / created_at);
/// '' when missing or unparseable so callers can fall back to server text.
String formatServerPlacedAt(Object? raw) {
  final t = DateTime.tryParse(raw?.toString().trim() ?? '');
  return t == null ? '' : formatOrderPlacedAt(t);
}

/// App language (en / fr / ar) for DateFormat, so month names, AM/PM and
/// weekdays follow the app and not the phone. Display only: dates sent to
/// the API keep their fixed 'en' / numeric formats.
String appDateLocale() => LocalizationService.currentLanguageCode;

DateFormat appDateFormat(String pattern) {
  final lang = appDateLocale();
  try {
    return DateFormat(localizeDatePattern(pattern, lang), lang);
  } catch (_) {
    return DateFormat(pattern, 'en');
  }
}

/// [pattern] written in English order ("MMM dd, yyyy hh:mm a"), adjusted for
/// [lang]: French and Arabic put the day first ("09 nov. 2026"), and French
/// uses the 24-hour clock ("14:05", not "02:05 PM"). English is unchanged.
/// French screens showed "nov. 06, 2026 10:47 AM" (test 9 Nov).
String localizeDatePattern(String pattern, String lang) {
  if (lang != 'fr' && lang != 'ar') return pattern;
  var p = pattern.replaceAllMapped(
    RegExp(r'(M{3,4}) (d{1,2}),? (y+)'),
    (m) => '${m[2]} ${m[1]} ${m[3]}',
  );
  // "MMM d" with no year (e.g. "Nov 9") → "9 MMM".
  p = p.replaceAllMapped(
    RegExp(r'^(M{3,4}) (d{1,2})$'),
    (m) => '${m[2]} ${m[1]}',
  );
  if (lang == 'fr') {
    p = p
        .replaceAllMapped(
            RegExp(r'hh:mm(:ss)? ?a'), (m) => 'HH:mm${m[1] ?? ''}')
        .replaceAllMapped(
            RegExp(r'\bh:mm(:ss)? ?a'), (m) => 'H:mm${m[1] ?? ''}');
  }
  return p;
}

/// Parses a server time (ISO or "Y-m-d H:i:s") into Mauritania time with
/// [toMauritaniaTime]; null when missing or unparseable. Date-only values
/// ("2026-11-30") have no time to convert and are returned as that day.
DateTime? parseServerTime(Object? raw) {
  final s = raw?.toString().trim() ?? '';
  if (s.isEmpty || s == 'null') return null;
  final t = DateTime.tryParse(s);
  if (t == null) return _parseServerFormatted(s);
  if (s.length <= 10) return t;
  return toMauritaniaTime(t);
}

/// Times the server already formatted in English and UTC, e.g. order
/// status logs "07 Nov 2026 07:39 AM" / "07 Nov 2026, 07:39 AM". They were
/// shown as sent: UTC (07:39 for an order placed at 13:09 phone time) with
/// an English month, scrambled in Arabic (phone check 7 Nov). Read as
/// Mauritania time (GMT); null for any other text.
DateTime? _parseServerFormatted(String s) {
  const patterns = [
    'dd MMM yyyy hh:mm a',
    'dd MMM yyyy, hh:mm a',
  ];
  for (final p in patterns) {
    try {
      final t = DateFormat(p, 'en').parseStrict(s);
      return toMauritaniaTime(t);
    } catch (_) {}
  }
  return null;
}

/// "Nov 03, 2026 10:45 AM" in Mauritania time and the app language from a raw
/// server time; text that isn't a date (already formatted) is returned as is.
String formatServerDateTime(
  Object? raw, {
  String pattern = 'MMM dd, yyyy hh:mm a',
}) {
  final s = raw?.toString().trim() ?? '';
  if (s.isEmpty || s == 'null') return '';
  final dt = parseServerTime(s);
  return dt == null ? s : appDateFormat(pattern).format(dt);
}

/// "Just now" / "5 min ago" / "3 h ago" / "2 d ago" in the app language
/// from a raw server time, then the date after a week; the raw text when it
/// can't be parsed.
String formatServerTimeAgo(Object? raw, {DateTime? now}) {
  final dt = parseServerTime(raw);
  if (dt == null) return raw?.toString() ?? '';
  final diff = (now ?? mauritaniaNow()).difference(dt);
  if (diff.inMinutes < 1) return S.current.cleaningJustNow;
  if (diff.inHours < 1) {
    return S.current.cleaningBookingMinutesAgo(diff.inMinutes.toString());
  }
  if (diff.inDays < 1) {
    return S.current.cleaningBookingHoursAgo(diff.inHours.toString());
  }
  if (diff.inDays < 7) {
    return S.current.cleaningBookingDaysAgo(diff.inDays.toString());
  }
  return appDateFormat('dd MMM, yyyy').format(dt);
}

/// Every time in the app is shown in Mauritania time (Africa/Nouakchott,
/// UTC+0, no daylight saving), never in the phone's own zone.
///
/// The server stores times in GMT (`APP_TIMEZONE=GMT`), which is Mauritania
/// time. The app used to convert them to the phone's zone, so a phone set to
/// India showed an order placed at 06:03 PM as 11:33 PM while the customer
/// app showed 06:03 PM (test 1 Dec 2026; the admin panel had the same 5h30
/// bug, praveensigo/saimpex-admin-phase2#63).
///
/// A Mauritania time is a UTC [DateTime]: its fields are the Nouakchott
/// wall clock, and differences with other instants stay correct.
DateTime toMauritaniaTime(DateTime t) {
  if (t.isUtc) return t;
  // An offset-less server time ("2026-12-01 18:03:00") is parsed as
  // phone-local; its fields are already GMT, so keep them as they are.
  return DateTime.utc(
    t.year,
    t.month,
    t.day,
    t.hour,
    t.minute,
    t.second,
    t.millisecond,
    t.microsecond,
  );
}

/// The current moment as Mauritania wall-clock time. Use it instead of
/// [DateTime.now] for anything about dates or clock times: "Today" labels,
/// today's working hours, date pickers, countdowns to a time of day. (Only
/// file names and pure timers may use the phone clock.)
DateTime mauritaniaNow() => DateTime.now().toUtc();

/// Old name of [toMauritaniaTime], kept so branches written before the
/// rename (e.g. #147, water payment summary) still build. Same result:
/// Mauritania time, never the phone zone.
@Deprecated('Use toMauritaniaTime')
DateTime serverTimeToLocal(DateTime t) => toMauritaniaTime(t);

String formatRatingCount(int? value) {
  if (value == null) return "0";

  if (value < 1000) {
    return value.toString(); // 1, 999 etc.
  } else if (value < 1000000) {
    // Thousands → 1K, 1.2K, 999K
    double result = value / 1000;
    return "${result.toStringAsFixed(result < 10 ? 1 : 0)}K+";
  } else {
    // Millions → 1M, 1.5M, 10M
    double result = value / 1000000;
    return "${result.toStringAsFixed(result < 10 ? 1 : 0)}M+";
  }
}

/// Calculate bearing (direction) between two GPS coordinates using the haversine formula
///
/// Returns bearing in degrees (0-360), where:
/// - 0° = North
/// - 90° = East
/// - 180° = South
/// - 270° = West
///
/// Formula: bearing = atan2(sin(Δlong) * cos(lat2), cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(Δlong))
///
/// [lat1] Latitude of the starting point in degrees
/// [lon1] Longitude of the starting point in degrees
/// [lat2] Latitude of the destination point in degrees
/// [lon2] Longitude of the destination point in degrees
///
/// Returns bearing in degrees (0-360)
double calculateBearing(double lat1, double lon1, double lat2, double lon2) {
  // Convert degrees to radians
  final lat1Rad = lat1 * math.pi / 180;
  final lat2Rad = lat2 * math.pi / 180;
  final deltaLonRad = (lon2 - lon1) * math.pi / 180;

  // Calculate bearing using haversine formula
  final y = math.sin(deltaLonRad) * math.cos(lat2Rad);
  final x =
      math.cos(lat1Rad) * math.sin(lat2Rad) -
      math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(deltaLonRad);

  // Calculate bearing in radians, then convert to degrees
  final bearingRad = math.atan2(y, x);
  final bearingDeg = bearingRad * 180 / math.pi;

  // Normalize to 0-360 range
  return (bearingDeg + 360) % 360;
}

/// Smooth bearing changes to prevent jittery rotation
///
/// Uses interpolation (lerp) to gradually transition between bearings.
/// Handles the 360/0 degree wrap-around case (e.g., transitioning from 350° to 10°
/// should go through 0°, not backwards).
///
/// [currentBearing] The newly calculated bearing in degrees (0-360)
/// [previousBearing] The previous bearing in degrees (0-360)
/// [smoothingFactor] Interpolation factor between 0.0 (no smoothing) and 1.0 (full smoothing)
///                   Default is 0.3 for smooth but responsive rotation
///
/// Returns smoothed bearing in degrees (0-360)
double smoothBearing(
  double currentBearing,
  double previousBearing, {
  double smoothingFactor = 0.3,
}) {
  // Handle wrap-around case (e.g., 350° to 10°)
  double diff = currentBearing - previousBearing;

  // Normalize difference to -180 to 180 range
  if (diff > 180) {
    diff -= 360;
  } else if (diff < -180) {
    diff += 360;
  }

  // Calculate smoothed bearing
  double smoothedBearing = previousBearing + (diff * smoothingFactor);

  // Normalize to 0-360 range
  return (smoothedBearing + 360) % 360;
}

/// Calculate distance between two GPS coordinates using Haversine formula
///
/// Returns distance in meters
///
/// [lat1] Latitude of the first point in degrees
/// [lon1] Longitude of the first point in degrees
/// [lat2] Latitude of the second point in degrees
/// [lon2] Longitude of the second point in degrees
///
/// Returns distance in meters
double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
  const double earthRadius = 6371000; // Earth radius in meters

  // Convert degrees to radians
  final lat1Rad = lat1 * math.pi / 180;
  final lat2Rad = lat2 * math.pi / 180;
  final deltaLatRad = (lat2 - lat1) * math.pi / 180;
  final deltaLonRad = (lon2 - lon1) * math.pi / 180;

  // Haversine formula
  final a =
      math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
      math.cos(lat1Rad) *
          math.cos(lat2Rad) *
          math.sin(deltaLonRad / 2) *
          math.sin(deltaLonRad / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

  return earthRadius * c;
}

void showConfirmationBottomSheet({
  required BuildContext context,
  required String title,
  required String message,
  required String leftButtonText,
  required String rightButtonText,
  required VoidCallback onConfirm,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20),
        topRight: Radius.circular(20),
      ),
    ),
    builder: (context) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.3,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  title,
                  style: appFont('Rubik', 
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF333E63),
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFFE5E5E5),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 20,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: appFont('Rubik', 
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF1F2937),
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFF1EE),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          leftButtonText,
                          style: appFont('Rubik', 
                            color: const Color(0xFFFF5216),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onConfirm();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF5216),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          rightButtonText,
                          style: appFont('Rubik', 
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

String translateOffreToEnglish(String name, String langCode) {
  if (langCode != 'en') return name;
  final trimmed = name.trim();
  final trimmedLower = trimmed.toLowerCase();
  
  // Direct matches
  if (trimmedLower == 'offre') return 'Offer';
  if (trimmedLower == 'offres') return 'Offers';
  if (trimmedLower == 'offre combo' || trimmedLower == 'combo offre') return 'Combo Offer';
  if (trimmedLower == 'offre basic' || trimmedLower == 'basic offre') return 'Basic Offer';
  if (trimmedLower == 'offre premium' || trimmedLower == 'premium offre') return 'Premium Offer';
  
  // Month mappings in French (e.g. "offre 1 mois" -> "1 Month Offer")
  final moisRegex = RegExp(r'^offre\s+(\d+)\s+mois$', caseSensitive: false);
  if (moisRegex.hasMatch(trimmedLower)) {
    final match = moisRegex.firstMatch(trimmedLower);
    final number = match?.group(1);
    if (number != null) {
      return '$number Month Offer';
    }
  }

  // Year mappings in French (e.g. "offre 1 an" -> "1 Year Offer")
  final anRegex = RegExp(r'^offre\s+(\d+)\s+an(s)?$', caseSensitive: false);
  if (anRegex.hasMatch(trimmedLower)) {
    final match = anRegex.firstMatch(trimmedLower);
    final number = match?.group(1);
    if (number != null) {
      return '$number Year Offer';
    }
  }

  // General mappings for prefixes
  if (trimmedLower.startsWith('offre ')) {
    var remainder = trimmed.substring(6).trim();
    // Translate some common French adjectives
    if (remainder.toLowerCase() == 'mensuelle' || remainder.toLowerCase() == 'mensuel') {
      remainder = 'Monthly';
    } else if (remainder.toLowerCase() == 'annuelle' || remainder.toLowerCase() == 'annuel') {
      remainder = 'Annual';
    } else if (remainder.toLowerCase() == 'gratuite' || remainder.toLowerCase() == 'gratuit') {
      remainder = 'Free';
    } else if (remainder.toLowerCase() == "d'essai") {
      remainder = 'Trial';
    } else if (remainder.isNotEmpty) {
      remainder = '${remainder[0].toUpperCase()}${remainder.substring(1)}';
    }
    return '$remainder Offer';
  }
  
  // General mappings for suffixes
  if (trimmedLower.endsWith(' offre')) {
    var remainder = trimmed.substring(0, trimmed.length - 6).trim();
    if (remainder.toLowerCase() == 'mensuelle' || remainder.toLowerCase() == 'mensuel') {
      remainder = 'Monthly';
    } else if (remainder.toLowerCase() == 'annuelle' || remainder.toLowerCase() == 'annuel') {
      remainder = 'Annual';
    } else if (remainder.toLowerCase() == 'gratuite' || remainder.toLowerCase() == 'gratuit') {
      remainder = 'Free';
    } else if (remainder.toLowerCase() == "d'essai") {
      remainder = 'Trial';
    } else if (remainder.isNotEmpty) {
      remainder = '${remainder[0].toUpperCase()}${remainder.substring(1)}';
    }
    return '$remainder Offer';
  }
  
  // Fallback: If it contains "offre" (case-insensitive) but wasn't caught by prefix/suffix,
  // let's replace "offre" with "Offer" and "offres" with "Offers".
  if (trimmedLower.contains('offre')) {
    String replaced = trimmed
      .replaceAll(RegExp(r'\boffres\b', caseSensitive: false), 'Offers')
      .replaceAll(RegExp(r'\boffre\b', caseSensitive: false), 'Offer');
    return replaced;
  }
  
  return name;
}


/// Grocery (2) and local store (11) share the store screens; restaurant (1)
/// has its own. Checks that compared only with "2" sent local stores down
/// the restaurant path (restaurant categories, preparation time).
bool isStoreVendorType(Object? vendorType) {
  final t = vendorType?.toString().trim();
  return t == '2' || t == '11';
}

/// A discount price only counts when it is above 0 and below the price; the
/// customer pays the normal price otherwise (an item with price 200 and
/// discount 900 was shown as 900 with 200 crossed out).
bool isRealDiscount(Object? price, Object? discount) {
  final p = double.tryParse('${price ?? ''}'.trim());
  final d = double.tryParse('${discount ?? ''}'.trim());
  return p != null && d != null && d > 0 && d < p;
}

/// True when both are numbers and the discount is above the price, which the
/// server refuses.
bool isDiscountAbovePrice(Object? price, Object? discount) {
  final p = double.tryParse('${price ?? ''}'.trim());
  final d = double.tryParse('${discount ?? ''}'.trim());
  return p != null && d != null && d > p;
}
