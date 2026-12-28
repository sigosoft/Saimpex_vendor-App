import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/utils/widgets/word_fit_text.dart';

void main() {
  testWidgets('a long word is shrunk to fit, not broken', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 60,
            child: WordFitText(
              'Blanket',
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('Blanket'));
    expect(text.style!.fontSize! <= 11, isTrue);
    // One line: the word was not split.
    final box = tester.renderObject<RenderBox>(find.text('Blanket'));
    expect(box.size.height < 20, isTrue);
  });
}
