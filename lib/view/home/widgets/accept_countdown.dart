import 'dart:async';
import 'package:flutter/material.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/accept_deadline.dart';

/// "Accept within 04:32" on a new order (BUG-028). Counts down by the
/// server's clock; at zero the server cancels the order.
class AcceptCountdown extends StatefulWidget {
  const AcceptCountdown({super.key, required this.deadline});
  final DateTime deadline;

  @override
  State<AcceptCountdown> createState() => _AcceptCountdownState();
}

class _AcceptCountdownState extends State<AcceptCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var left = AcceptDeadline.remaining(widget.deadline);
    if (left.isNegative) left = Duration.zero;
    final mm = left.inMinutes.toString().padLeft(2, '0');
    final ss = (left.inSeconds % 60).toString().padLeft(2, '0');
    final urgent = left.inSeconds <= 60;
    final color = urgent ? const Color(0xFFDC2626) : const Color(0xFFB45309);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer_outlined, size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${S.of(context).rsAcceptWithin} $mm:$ss',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
