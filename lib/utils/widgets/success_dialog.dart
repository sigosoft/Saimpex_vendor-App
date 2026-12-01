import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/utils/widgets/dialog_close_button.dart';

class SuccessDialog extends StatelessWidget {
  final String message;

  const SuccessDialog({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.22,
        // 4 + the close button's 22 px half-size keeps the × where it was
        // (16 + 10) while its whole tap area stays inside the dialog.
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    "lib/assets/images/Success vendor.png",
                    width: 60,
                    height: 60,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: appFont('Rubik', 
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

void showSuccessDialog(String message) {
  Get.dialog(SuccessDialog(message: message), barrierDismissible: true);
}
