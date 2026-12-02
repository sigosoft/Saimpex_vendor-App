import 'dart:async';

import 'package:flutter/material.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/utils/widgets/app_loader.dart';

/// Icon, a clean message and a Retry button. Shown when a screen's load
/// failed or took too long, instead of an endless loader or an empty list.
class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({
    super.key,
    this.message,
    this.onRetry,
    this.icon = Icons.cloud_off_rounded,
  });

  /// Already user-facing (use friendlyError). Defaults to "Couldn't load".
  final String? message;
  final VoidCallback? onRetry;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              message ?? S.current.errorLoadFailed,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, color: Colors.white, size: 20),
                label: Text(
                  S.current.retry,
                  style: const TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorPrimary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                ),
              ),
            ],
          ],
        ),
    );
    // Scrolls when the space is short; inside a list (unbounded height) it
    // simply takes its own height.
    return LayoutBuilder(
      builder: (context, constraints) => Center(
        child: constraints.hasBoundedHeight
            ? SingleChildScrollView(child: content)
            : content,
      ),
    );
  }
}

/// How long a full-screen loader may spin before Retry is offered.
const Duration kLoadingTimeLimit = Duration(seconds: 30);

/// Wraps a screen's loading indicator. While it is on screen longer than
/// [timeout] it is replaced by [ErrorRetryView] ("Taking too long" + Retry).
/// Retry calls [onRetry] (the screen's load) and shows the loader again.
///
/// Usage: `isLoading ? LoadingTimeout(onRetry: _load) : content`.
class LoadingTimeout extends StatefulWidget {
  const LoadingTimeout({
    super.key,
    required this.onRetry,
    this.child,
    this.timeout = kLoadingTimeLimit,
  });

  final VoidCallback onRetry;

  /// The loader; defaults to [AppLoader].
  final Widget? child;
  final Duration timeout;

  @override
  State<LoadingTimeout> createState() => _LoadingTimeoutState();
}

class _LoadingTimeoutState extends State<LoadingTimeout> {
  Timer? _timer;
  bool _timedOut = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer(widget.timeout, () {
      if (mounted) setState(() => _timedOut = true);
    });
  }

  void _retry() {
    setState(() => _timedOut = false);
    _start();
    widget.onRetry();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_timedOut) {
      return ErrorRetryView(
        icon: Icons.hourglass_empty_rounded,
        message: S.current.errorTakingTooLong,
        onRetry: _retry,
      );
    }
    return widget.child ?? const AppLoader();
  }
}
