import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';

/// Keeps a home screen's lists current without the vendor pulling them down:
/// [refreshLive] runs on a push, when the app comes back to the foreground,
/// and every 30 seconds while the screen is on top.
mixin LiveRefresh<T extends StatefulWidget> on State<T> {
  Timer? _poll;
  Timer? _pushDebounce;
  StreamSubscription<Object?>? _pushSub;
  late final AppLifecycleListener _lifecycle;

  /// Reload quietly: no loader, and keep what is shown when it fails.
  Future<void> refreshLive();

  /// Whether the timer should reload now (only on the tabs with a list).
  bool get liveRefreshWanted => true;

  /// Overridden in tests.
  Stream<Object?> get livePushes => FirebaseMessaging.onMessage;

  @override
  void initState() {
    super.initState();
    _pushSub = livePushes.listen((_) {
      // Several pushes can arrive together; one refresh is enough.
      _pushDebounce?.cancel();
      _pushDebounce = Timer(const Duration(milliseconds: 800), refreshLive);
    });
    _lifecycle = AppLifecycleListener(
      onResume: () {
        refreshLive();
        _startPolling();
      },
      onHide: _stopPolling,
    );
    _startPolling();
  }

  @override
  void dispose() {
    _stopPolling();
    _pushDebounce?.cancel();
    _pushSub?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(const Duration(seconds: 30), (_) {
      // Skip while another screen (order details, a sheet) is on top.
      final onTop = ModalRoute.of(context)?.isCurrent ?? true;
      if (onTop && liveRefreshWanted) refreshLive();
    });
  }

  void _stopPolling() {
    _poll?.cancel();
    _poll = null;
  }
}
