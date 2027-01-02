import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/repeated_photo.dart';

void main() {
  for (final lang in ['en', 'fr', 'ar']) {
    testWidgets('$lang: the warning names the options and the vendor decides', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final dir = Directory.systemTemp.createTempSync('repeated_photo');
      addTearDown(() => dir.deleteSync(recursive: true));
      final photo = File('${dir.path}/chilli.jpg')..writeAsStringSync('chilli');
      await tester.runAsync(() async {
        for (final out in ['$lang-1', '$lang-2']) {
          await rememberPickedPhoto(pickedPath: photo.path, uploadPath: out);
        }
      });

      late BuildContext screen;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          supportedLocales: S.delegate.supportedLocales,
          localizationsDelegates: const [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) {
              screen = context;
              return const Scaffold();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<bool> ask() => confirmRepeatedPhotos(screen, [
        (name: 'FANTA', imagePath: '$lang-1'),
        (name: 'COCA', imagePath: '$lang-2'),
      ]);

      var answer = ask();
      await tester.pumpAndSettle();
      expect(find.textContaining('FANTA, COCA'), findsOneWidget);
      await tester.tap(find.text(S.of(screen).repeatedPhotoCheck));
      await tester.pumpAndSettle();
      expect(await answer, isFalse);

      answer = ask();
      await tester.pumpAndSettle();
      await tester.tap(find.text(S.of(screen).repeatedPhotoSaveAnyway));
      await tester.pumpAndSettle();
      expect(await answer, isTrue);

      // No repeated photo: nothing to ask.
      expect(
        await confirmRepeatedPhotos(screen, [
          (name: 'FANTA', imagePath: '$lang-1'),
        ]),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
