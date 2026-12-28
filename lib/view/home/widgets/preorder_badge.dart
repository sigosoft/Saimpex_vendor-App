import 'package:saimpex_vendor/controller/preorders_controller.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:saimpex_vendor/generated/l10n.dart';

const Color preorderColor = Color(0xFF7C3AED);
const Color preorderTint = Color(0xFFEDE9FE);

/// Delivery time of a pre-order in Mauritania time, e.g. "02/11 13:30"
/// (DD/MM, 24 h).
String formatPreorderTime(DateTime time) =>
    DateFormat('dd/MM HH:mm').format(toMauritaniaTime(time));

/// "In 1 h 20 min" / "In 15 min" / "Due now".
String preorderDueText(DateTime time) {
  final minutes = time.difference(mauritaniaNow()).inMinutes;
  if (minutes <= 0) return S.current.preorderDueNow;
  if (minutes < 60) return S.current.dueInMinutes('$minutes');
  return S.current.dueInHoursMinutes('${minutes ~/ 60}', '${minutes % 60}');
}

/// "Pre-order · 02/11 13:30" chip shown next to the order id.
/// No Figma screen for pre-orders: built in the style of the order card chips.
class PreorderBadge extends StatelessWidget {
  const PreorderBadge({super.key, required this.scheduledFor});

  final DateTime scheduledFor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: preorderTint,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.schedule, size: 12, color: preorderColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${S.of(context).preorderBadge} · ${formatPreorderTime(scheduledFor)}',
              textDirection: Directionality.of(context),
              style: appFont('Rubik', 
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: preorderColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// [PreorderBadge] for the order [orderId] when it is an upcoming pre-order,
/// nothing for a normal order. The pharmacy lists carry no `scheduled_for`,
/// so the time comes from GET preorders ([PreordersController]).
class PreorderBadgeForOrder extends StatefulWidget {
  const PreorderBadgeForOrder({
    super.key,
    required this.orderId,
    this.loadIfUnknown = false,
    this.padding = EdgeInsets.zero,
  });

  final Object? orderId;

  /// Order details can open from a notification before any list has loaded
  /// the pre-orders: ask for them when this order isn't among them.
  final bool loadIfUnknown;

  /// Space around the badge; none is taken when it is hidden.
  final EdgeInsets padding;

  @override
  State<PreorderBadgeForOrder> createState() => _PreorderBadgeForOrderState();
}

class _PreorderBadgeForOrderState extends State<PreorderBadgeForOrder> {
  final PreordersController _preorders =
      Get.isRegistered<PreordersController>()
      ? Get.find<PreordersController>()
      // permanent: a second Home, opened from a notification, must not
      // take it away from the badges already listening.
      : Get.put(PreordersController(), permanent: true);

  @override
  void initState() {
    super.initState();
    if (widget.loadIfUnknown &&
        _preorders.forOrder(widget.orderId?.toString()) == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _preorders.fetch());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _preorders,
      builder: (context, _) {
        final order = _preorders.forOrder(widget.orderId?.toString());
        if (order == null) return const SizedBox.shrink();
        return Padding(
          padding: widget.padding,
          // Its own width: a list stretched it across the screen.
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: PreorderBadge(scheduledFor: order.scheduledFor),
          ),
        );
      },
    );
  }
}
