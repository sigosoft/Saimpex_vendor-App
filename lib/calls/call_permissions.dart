import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/resources/fonts.dart';

/// Microphone access for calls: a short reason first, then the system prompt;
/// when it was refused for good, a link to the app's settings.
class CallPermissions {
  CallPermissions._();

  static Future<bool> ensureMicrophone() async {
    var status = await Permission.microphone.status;
    if (status.isGranted) return true;

    if (status.isPermanentlyDenied || status.isRestricted) {
      await _askForSettings();
      return false;
    }

    final go = await _dialog(
      title: S.current.callMicTitle,
      body: S.current.callMicRationale,
      confirm: S.current.callContinue,
    );
    if (go != true) return false;

    status = await Permission.microphone.request();
    if (status.isGranted) return true;
    if (status.isPermanentlyDenied) {
      await _askForSettings();
    } else {
      Fluttertoast.showToast(msg: S.current.callMicDenied);
    }
    return false;
  }

  static Future<void> _askForSettings() async {
    final open = await _dialog(
      title: S.current.callMicTitle,
      body: S.current.callMicDenied,
      confirm: S.current.callOpenSettings,
    );
    if (open == true) await openAppSettings();
  }

  static Future<bool?> _dialog({
    required String title,
    required String body,
    required String confirm,
  }) => Get.dialog<bool>(
    AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        title,
        style: appFont(
          'Rubik',
          color: const Color(0xff111827),
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      content: Text(
        body,
        style: appFont('Rubik', color: const Color(0xff6B7280), fontSize: 14),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: Text(
            S.current.callNotNow,
            style: appFont('Rubik', color: const Color(0xff6B7280)),
          ),
        ),
        TextButton(
          onPressed: () => Get.back(result: true),
          child: Text(
            confirm,
            style: appFont(
              'Rubik',
              color: const Color(0xffFF5216),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
