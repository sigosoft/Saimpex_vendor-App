import 'package:flutter/material.dart';

/// Text that never breaks inside a word. When its longest word is wider than
/// the space it has (a narrow three-per-row tile), the font is made smaller
/// until that word fits (down to [minFontSize]); only then does it wrap
/// between words. HS-16 "word wrap": "Blanke / t".
class WordFitText extends StatelessWidget {
  const WordFitText(
    this.text, {
    super.key,
    required this.style,
    this.maxLines = 2,
    this.minFontSize = 8,
    this.textAlign = TextAlign.center,
  });

  final String text;
  final TextStyle style;
  final int maxLines;
  final double minFontSize;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        var size = style.fontSize ?? 14;
        final maxWidth = constraints.maxWidth;
        if (maxWidth.isFinite) {
          final words = text.trim().split(RegExp(r'\s+'));
          final scale = MediaQuery.textScalerOf(context);
          double widest(double fs) {
            var w = 0.0;
            for (final word in words) {
              final tp = TextPainter(
                text: TextSpan(text: word, style: style.copyWith(fontSize: fs)),
                textDirection: Directionality.of(context),
                textScaler: scale,
                maxLines: 1,
              )..layout();
              if (tp.width > w) w = tp.width;
            }
            return w;
          }

          while (size > minFontSize && widest(size) > maxWidth) {
            size -= 0.5;
          }
        }
        return Text(
          text,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(fontSize: size),
        );
      },
    );
  }
}
