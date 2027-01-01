import 'package:flutter/material.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/resources/fonts.dart';

/// A notification SAIMPEX sent to everyone (all users, or all stores of a
/// kind): the server keeps it without a `user_id`. One for this store only
/// always has one.
bool isSentToEveryone(Object? userId) =>
    userId == null || userId.toString().trim().isEmpty;

/// "Announcement", above such a notification in the list. No Figma screen:
/// drawn like the app's other small labels.
class AnnouncementTag extends StatelessWidget {
  const AnnouncementTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE8E0),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          S.of(context).announcement,
          style: appFont(
            'Rubik',
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: const Color(0xFFFF5216),
          ),
        ),
      ),
    );
  }
}
