import 'package:flutter/material.dart';

/// The × in the corner of a dialog or bottom sheet.
///
/// The old ones were a bare 20 px icon inside a GestureDetector, so a finger
/// that landed a little off hit the dialog body and nothing happened ("the
/// close x is not working", 1 Dec 2026). This keeps the same icon but gives it
/// a 44 × 44 tap area.
///
/// It closes its own route with [Navigator.maybePop] rather than `Get.back()`:
/// in GetX 4.7 `Get.back()` closes an open snackbar instead of the dialog.
/// Pass [onPressed] when the dialog needs to do more than close, or [result]
/// to return a value to `showDialog`.
class DialogCloseButton extends StatelessWidget {
  const DialogCloseButton({
    super.key,
    this.onPressed,
    this.result,
    this.color = const Color(0xFF94A3B8),
    this.iconSize = 20,
    this.icon = Icons.close,
  });

  final VoidCallback? onPressed;
  final Object? result;
  final Color color;
  final double iconSize;
  final IconData icon;

  static const double tapSize = 44;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: MaterialLocalizations.of(context).closeButtonTooltip,
      child: InkResponse(
        onTap: onPressed ?? () => Navigator.of(context).maybePop(result),
        radius: tapSize / 2,
        child: SizedBox(
          width: tapSize,
          height: tapSize,
          child: Center(child: Icon(icon, color: color, size: iconSize)),
        ),
      ),
    );
  }
}
