import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:saimpex_vendor/calls/call_manager.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:saimpex_vendor/utils/utils.dart' show showToast;
import 'package:url_launcher/url_launcher.dart';

const _orange = Color(0xFFFF5216);

/// Directions to the exact pin. Google Maps opens in its app when installed,
/// otherwise in the browser (Android and iOS).
@visibleForTesting
Uri directionsUri(double latitude, double longitude) => Uri.https(
      'www.google.com',
      '/maps/dir/',
      {'api': '1', 'destination': '$latitude,$longitude'},
    );

Future<void> openDirections(BuildContext context, double latitude, double longitude) async {
  HapticFeedback.lightImpact();
  var opened = false;
  try {
    opened = await launchUrl(directionsUri(latitude, longitude), mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!opened && context.mounted) showToast(context, S.of(context).mapsOpenFailed);
}

/// Get Directions and Call Customer, for a provider who goes to the customer.
/// Each one shows only when the booking has a pin / a phone number.
class CustomerVisitButtons extends StatelessWidget {
  const CustomerVisitButtons({super.key, this.latitude, this.longitude, this.phone});

  final double? latitude;
  final double? longitude;
  final String? phone;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final lat = latitude;
    final lng = longitude;
    final hasPin = lat != null && lng != null && !(lat == 0 && lng == 0);
    final number = phone?.trim() ?? '';
    final buttons = [
      if (hasPin)
        _button(Icons.directions_outlined, s.getDirections, () => openDirections(context, lat, lng), filled: true),
      if (number.isNotEmpty)
        _button(Icons.phone_outlined, s.callCustomer, () => CallManager.dial(number)),
    ];
    if (buttons.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: buttons[i]),
        ],
      ],
    );
  }

  Widget _button(IconData icon, String label, VoidCallback onTap, {bool filled = false}) {
    final color = filled ? Colors.white : _orange;
    return Material(
      color: filled ? _orange : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _orange),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: appFont('Inter', color: color, fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
