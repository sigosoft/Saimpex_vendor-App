import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/utils/localization_service.dart';
import 'package:saimpex_vendor/view/splash/splash.dart';

/// What a screen that fails to build shows instead of the red/grey error
/// screen: a friendly message and Retry.
///
/// Retry goes back to the start screen (Home, or Login when signed out).
/// Rebuilding the same broken screen only throws the same error again, which
/// forced vendors to close and reopen the app.
///
/// On test (dev-server) builds [showTechnical] also shows the exception and the
/// top of its stack trace, so a tester's screenshot names the cause. Live builds
/// never show it.
class FriendlyErrorBox extends StatelessWidget {
  const FriendlyErrorBox({
    super.key,
    this.details,
    this.showTechnical = false,
  });

  final FlutterErrorDetails? details;
  final bool showTechnical;

  static void _rebuild(Element element) {
    element.markNeedsBuild();
    element.visitChildren(_rebuild);
  }

  /// The exception and the first lines of the stack, short enough to read.
  static String technicalText(FlutterErrorDetails d) {
    var text = d.exceptionAsString().trim();
    if (text.length > 400) text = '${text.substring(0, 400)}...';
    final stack = d.stack
        ?.toString()
        .split('\n')
        .where((l) => l.trim().isNotEmpty)
        .take(4)
        .join('\n');
    return stack == null || stack.isEmpty ? text : '$text\n\n$stack';
  }

  @override
  Widget build(BuildContext context) {
    final rtl = LocalizationService.currentLanguageCode == 'ar';
    final d = details;
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: ClipRect(
        child: Material(
          color: Colors.white,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    S.current.errorScreenFailed,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
                  ),
                  if (showTechnical && d != null) ...[
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 240),
                      child: SingleChildScrollView(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: SelectableText(
                            'Test build, technical details:\n${technicalText(d)}',
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.3,
                              color: Colors.red.shade900,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () {
                      try {
                        Get.offAll(() => Splash());
                        return;
                      } catch (_) {}
                      final root = WidgetsBinding.instance.rootElement;
                      if (root != null) _rebuild(root);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: colorPrimary,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        S.current.retry,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
