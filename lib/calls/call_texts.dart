import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Texts for the system incoming-call screen. It can be shown from the
/// background isolate (app closed), where GetX translations are not loaded, so
/// the language is read from the saved app language (`selected_locale`, saved
/// with `savename`, which JSON-encodes it).
class CallTexts {
  CallTexts._(
    this.accept,
    this.decline,
    this.missed,
    this.caller,
    this.order,
    this.privacy,
  );

  final String accept;
  final String decline;
  final String missed;

  /// Who is calling when the push has no name (the driver of the order).
  final String caller;

  /// "Order @code".
  final String order;

  /// Line at the bottom of the ringing screen, as on the call screen.
  final String privacy;

  /// "Driver · Order @code", the line under the name on the call screen.
  String orderLine(String code) =>
      code.isEmpty ? caller : '$caller · ${order.replaceAll('@code', code)}';

  static Future<CallTexts> load() async {
    String code = 'ar';
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('selected_locale');
      if (raw != null) code = '${jsonDecode(raw)}';
    } catch (_) {}
    return switch (code) {
      'en' => CallTexts._(
        'Accept',
        'Decline',
        'Missed call',
        'Driver',
        'Order @code',
        'Free call over the internet. Phone numbers stay private.',
      ),
      'fr' => CallTexts._(
        'Répondre',
        'Refuser',
        'Appel manqué',
        'Livreur',
        'Commande @code',
        'Appel gratuit par internet. Les numéros restent privés.',
      ),
      _ => CallTexts._(
        'رد',
        'رفض',
        'مكالمة فائتة',
        'السائق',
        'الطلب @code',
        'مكالمة مجانية عبر الإنترنت. تبقى أرقام الهواتف خاصة.',
      ),
    };
  }
}
