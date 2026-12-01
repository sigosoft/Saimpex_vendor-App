import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:flutter/material.dart';
import 'package:saimpex_vendor/utils/widgets/dialog_close_button.dart';

import '../../../generated/l10n.dart';

class VendorSuccessDialog extends StatelessWidget {
  const VendorSuccessDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: size.width * 0.82,
        height: size.height * 0.19,
        // 4 + the close button's 22 px half-size keeps the × where it was.
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 44 × 44 tap area; it was a bare 20 px icon that was easy to miss.
            const Align(
              alignment: Alignment.topRight,
              child: DialogCloseButton(color: Colors.grey),
            ),
            Image.asset(
              'lib/assets/images/Success vendor.png',
              width: 50,
              height: 50,
            ),
            const SizedBox(height: 16),
            Text(
              S.of(context).orderAcceptedSuccessfully,
              style: appFont('Rubik', 
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
