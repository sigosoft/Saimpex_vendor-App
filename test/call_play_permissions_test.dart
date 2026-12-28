import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Play asks for a declaration with a demo video for each foreground service
/// permission, and blocks a Production release until it has them.
void main() {
  final manifest = File(
    'android/app/src/main/AndroidManifest.xml',
  ).readAsStringSync();

  for (final type in [
    'PHONE_CALL',
    'MICROPHONE',
    'CAMERA',
    'MEDIA_PROJECTION',
  ]) {
    test('FOREGROUND_SERVICE_$type is removed from the app', () {
      expect(
        manifest,
        matches(
          RegExp(
            'android\\.permission\\.FOREGROUND_SERVICE_$type"\\s+'
            'tools:node="remove"',
          ),
        ),
      );
    });
  }

  test('calls do not ask for the ongoing-call service', () {
    final source = File('lib/calls/call_system.dart').readAsStringSync();
    expect(
      source,
      contains(
        'callingNotification: const NotificationParams(showNotification: false)',
      ),
    );
  });
}
