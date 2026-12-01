import 'dart:async';

import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/utils/widgets/dialog_close_button.dart';

/// Result popup after an order action (Accept, Prepare, Ready, Reject…).
///
/// A success closes itself after [autoCloseAfter]: the popups stayed open
/// until tapped, after every action (test report, 1 Dec 2026). A failure
/// ([isError]) stays until it is dismissed, so the reason is not missed.
class SuccessDialog extends StatefulWidget {
  final String message;
  final bool isError;
  final Duration? autoCloseAfter;

  const SuccessDialog({
    super.key,
    required this.message,
    this.isError = false,
    this.autoCloseAfter,
  });

  @override
  State<SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<SuccessDialog> {
  Timer? _autoClose;

  @override
  void initState() {
    super.initState();
    final after = widget.autoCloseAfter;
    if (after != null) {
      _autoClose = Timer(after, () {
        if (!mounted) return;
        // Only this popup, and only while it is still on top: never a screen
        // or another dialog opened since.
        final route = ModalRoute.of(context);
        if (route != null && route.isCurrent) {
          Navigator.of(context).pop();
        }
      });
    }
  }

  @override
  void dispose() {
    _autoClose?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height * 0.22,
        ),
        // 4 + the close button's 22 px half-size keeps the × where it was
        // (16 + 10) while its whole tap area stays inside the dialog.
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          // The popup is as tall as its message (at least the old height),
          // with the message centred: a Center here took the whole screen
          // height (phone check, 1 Dec 2026).
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 28, 12, 20),
              child: Align(
                heightFactor: 1,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.isError)
                      Container(
                        width: 60,
                        height: 60,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFEE2E2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.error_outline,
                          color: Color(0xFFDC2626),
                          size: 36,
                        ),
                      )
                    else
                      Image.asset(
                        "lib/assets/images/Success vendor.png",
                        width: 60,
                        height: 60,
                      ),
                    const SizedBox(height: 16),
                    Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: appFont(
                        'Rubik',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1E293B),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Last in the Stack so it is on top of the message and gets the
            // tap; 44 × 44 tap area (it was a bare 20 px icon).
            const Positioned(
              right: 0,
              top: 0,
              child: DialogCloseButton(),
            ),
          ],
        ),
      ),
    );
  }
}

/// How long a success popup stays before it closes itself.
const Duration kSuccessPopupDuration = Duration(milliseconds: 2500);

void showSuccessDialog(String message) {
  Get.dialog(
    SuccessDialog(message: message, autoCloseAfter: kSuccessPopupDuration),
    barrierDismissible: true,
  );
}

/// A failed action (refused by the server, or no connection). Shown as a
/// popup rather than a toast: Fluttertoast did not show on Android 16, and
/// the screen's own context is often gone by then, so a failed Accept closed
/// its spinner with no message at all (test report, 1 Dec 2026).
void showFailureDialog(String message) {
  Get.dialog(
    SuccessDialog(message: message, isError: true),
    barrierDismissible: true,
  );
}
