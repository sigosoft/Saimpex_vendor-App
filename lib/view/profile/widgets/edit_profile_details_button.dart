import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:saimpex_vendor/view/profile/edit_profile.dart';

/// "Edit Profile Details" under the profile card of every account type.
/// Opens the name / photo / phone editor; [onReturn] reloads the card.
class EditProfileDetailsButton extends StatelessWidget {
  const EditProfileDetailsButton({super.key, required this.onReturn});

  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        onPressed: () async {
          await Get.to(() => const EditProfile());
          if (context.mounted) onReturn();
        },
        icon: const Icon(Icons.edit_outlined, size: 16, color: Colors.white),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              S.of(context).editProfileDetails,
              style: appFont(
                'Rubik',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right, size: 18, color: Colors.white),
          ],
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: colorPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }
}
