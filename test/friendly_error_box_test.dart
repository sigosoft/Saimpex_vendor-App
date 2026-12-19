import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/friendly_error_box.dart';

class _Boom extends StatelessWidget {
  const _Boom();
  @override
  Widget build(BuildContext context) =>
      throw StateError('boom-order-123 field was null');
}

/// Shows a screen that fails to build with [FriendlyErrorBox] as the error
/// widget, runs [checks], and always restores the original builder inside the
/// test (flutter_test requires that).
Future<void> _withFailingScreen(
  WidgetTester tester, {
  required bool showTechnical,
  required void Function() checks,
}) async {
  await S.load(const Locale('en'));
  final previous = ErrorWidget.builder;
  try {
    ErrorWidget.builder = (details) =>
        FriendlyErrorBox(details: details, showTechnical: showTechnical);
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: _Boom())));
    // The build error was swallowed by the error widget; consume it.
    expect(tester.takeException(), isA<StateError>());
    checks();
  } finally {
    ErrorWidget.builder = previous;
  }
}

void main() {
  testWidgets('test builds show the technical error and the Retry button', (
    tester,
  ) async {
    await _withFailingScreen(
      tester,
      showTechnical: true,
      checks: () {
        expect(find.text(S.current.errorScreenFailed), findsOneWidget);
        expect(
          find.textContaining('Test build, technical details'),
          findsOneWidget,
        );
        expect(
          find.textContaining('boom-order-123 field was null'),
          findsOneWidget,
        );
        expect(find.text(S.current.retry), findsOneWidget);
      },
    );
  });

  testWidgets('live builds never show the technical error', (tester) async {
    await _withFailingScreen(
      tester,
      showTechnical: false,
      checks: () {
        expect(find.text(S.current.errorScreenFailed), findsOneWidget);
        expect(find.textContaining('boom-order-123'), findsNothing);
        expect(find.textContaining('technical details'), findsNothing);
        expect(find.text(S.current.retry), findsOneWidget);
      },
    );
  });

  test('technicalText keeps a very long exception short', () {
    final d = FlutterErrorDetails(exception: 'x' * 2000);
    expect(FriendlyErrorBox.technicalText(d).length, lessThan(500));
  });
}
