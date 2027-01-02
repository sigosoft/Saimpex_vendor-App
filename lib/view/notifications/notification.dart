import 'package:saimpex_vendor/configs/app_environment.dart';
import 'package:saimpex_vendor/utils/open_over_home.dart';
import 'package:saimpex_vendor/utils/push_kind.dart';
import 'package:saimpex_vendor/calls/call_manager.dart';
import 'package:saimpex_vendor/calls/call_system.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:saimpex_vendor/view/support/support_chat.dart';
import 'package:saimpex_vendor/view/chat/OrderDriverChat.dart';
import 'package:saimpex_vendor/utils/localization_service.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/controller/home_controller.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/controller/order_details_controller.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/view/home/vendor_order_details.dart';
import 'package:saimpex_vendor/pharmacy/view/order_details_screen.dart';
import 'package:saimpex_vendor/water/model/home_order.dart';
import 'package:saimpex_vendor/home_cleaning/model/cleaning_booking.dart';
import 'package:saimpex_vendor/home_cleaning/view/booking_details_view.dart';
import 'package:saimpex_vendor/water/view/order_details/order_details_view.dart';
import 'package:saimpex_vendor/view/home/widgets/preorder_badge.dart';
import '../../utils/utils.dart';
import '../../utils/bidi_text.dart' show isolated;
import '../../utils/vendor_app_router.dart';
import '../../utils/vendor_app_type.dart';
import '../home/home.dart';

String? deviceToken;

/// Store notification data for later retrieval
Future<void> _storeNotificationData(Map<String, dynamic> data) async {
  try {
    // Store each key-value pair
    for (var entry in data.entries) {
      await savename("noti_data_${entry.key}", entry.value.toString());
    }
    // Mark that we have stored notification data
    await savename("has_noti_data", "1");
  } catch (e) {
    print("Error storing notification data: $e");
  }
}

/// In-app call pushes (data only, no `notification` part): `incoming_call`
/// rings through the system call screen, `call_update` ends or updates it.
/// Returns true when the push was a call push. The same push is ignored when it
/// comes twice within seconds (setNotifications can run more than once, which
/// registers a second listener).
bool handleCallPush(Map<String, dynamic> data, {required bool foreground}) {
  final type = data['type'];
  if (type != 'incoming_call' && type != 'call_update') return false;
  if (_isDuplicateCallPush(data)) return true;
  switch (type) {
    case 'incoming_call':
      // iOS rings through PushKit (AppDelegate), not through FCM.
      if (Platform.isIOS && !foreground) return true;
      unawaited(CallSystem.showIncoming(data));
      return true;
    case 'call_update':
      if (foreground && Get.isRegistered<CallManager>()) {
        CallManager.to.onCallUpdate(data);
      } else {
        unawaited(CallSystem.onUpdate(data));
      }
      return true;
  }
  return true;
}

final Map<String, DateTime> _recentCallPushes = {};

bool _isDuplicateCallPush(Map<String, dynamic> data) {
  final now = DateTime.now();
  _recentCallPushes.removeWhere(
    (_, at) => now.difference(at) > const Duration(seconds: 8),
  );
  final key = '${data['type']}:${data['uuid']}:${data['status']}';
  if (_recentCallPushes.containsKey(key)) return true;
  _recentCallPushes[key] = now;
  return false;
}

bool _isCallPush(Map<String, dynamic> data) =>
    data['type'] == 'incoming_call' || data['type'] == 'call_update';

/// Background handler
@pragma('vm:entry-point')
Future<void> onBackgroundMessage(RemoteMessage message) async {
  await AppEnvironment.loadForBackground();
  await Firebase.initializeApp();
  // Calls: awaited, since Android may stop this isolate as soon as the
  // handler returns, before the system call screen is shown.
  switch (message.data['type']) {
    case 'incoming_call':
      if (Platform.isIOS) return; // iOS rings through PushKit
      await CallSystem.showIncoming(message.data);
      return;
    case 'call_update':
      await CallSystem.onUpdate(message.data);
      return;
  }
  await savename("noti_count", "1");
  // A silent delivery update must not open its order the next time the app
  // starts: it is only for the notification log.
  if (isSilentPush(message.data)) return;
  // Save flag to indicate notification came in background
  await savename("pending_notification", "1");
  // Store notification data for later use
  await _storeNotificationData(message.data);

  if (message.data.containsKey('data')) {
    final data = message.data['data'];
    print("Background data: $data");
  }

  if (message.data.containsKey('notification')) {
    final notification = message.data['notification'];
    print("Background notification: $notification");
  }
}

/// Push `type` for the vendor's pre-order reminder (API §6.10).
const String preorderReminderType = 'preorder_reminder';

/// Message from SAIMPEX (Admin) about an order (API doc §6.37, task V17).
/// It carries an order_id but is not a new order: open the support chat.
const String adminMessageType = 'admin_message';

/// The order's driver wrote in the order chat (backend DriverChatController,
/// 18 Dec). Carries an order_id but is not a new order: opens that chat.
const String orderChatType = 'order_chat';

/// Service booking pushes (backend #168, API_CHANGELOG 7 Nov): a new
/// laundry / car wash / home cleaning / gas booking, and a customer cancel.
/// data: {type, booking_id, order_id, order_type (7–10), is_booking: "1"}.
const String newServiceBookingType = 'new_service_booking';
const String serviceBookingCancelledType = 'service_booking_cancelled';

class FCM {
  final streamCtlr = StreamController<String>.broadcast();
  final titleCtlr = StreamController<String>.broadcast();
  final bodyCtlr = StreamController<String>.broadcast();

  static final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static String cleanOrderNumber(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    var cleaned = raw.trim();
    while (cleaned.startsWith('#')) {
      cleaned = cleaned.substring(1).trim();
    }
    // A bare database id is shown the way the order lists show it
    // ("ORD-001474", not "#1474"; test day V-B8).
    if (RegExp(r'^\d+$').hasMatch(cleaned)) {
      return 'ORD-${cleaned.padLeft(6, '0')}';
    }
    if (cleaned.startsWith('ORD-')) return cleaned;
    return '#$cleaned';
  }

  /// "#HCVRQZLW" in a booking push text (letters only is allowed, unlike
  /// order numbers), or null.
  static String? bookingCodeFromText(String? text) {
    if (text == null || text.isEmpty) return null;
    return RegExp(r'#([A-Za-z0-9]{5,})').firstMatch(text)?.group(1);
  }

  static String? extractOrderCodeFromText(String? text) {
    if (text == null || text.isEmpty) return null;
    final regExp = RegExp(r'#?[A-Za-z0-9_-]*\d{3,}');
    final match = regExp.firstMatch(text);
    return match?.group(0);
  }

  /// Saves this phone's push token on the current login (backend: one push
  /// token per login, 2 Dec, issue #205). It used to log in again in the
  /// background with the saved password: each of those logins made a new
  /// login row holding the token, so a logout (which now removes only the
  /// current row) left the phone still getting pushes. Called at every app
  /// start while logged in, so phones logged in before the change register
  /// their token too.
  static Future<void> syncFcmToken(String token) async {
    try {
      final isLoggedIn = await isUserLoggedIn();
      if (!isLoggedIn || token.isEmpty) return;
      final savedToken = await getSavedObject("token");
      if (savedToken != null) DioClient().updateToken(savedToken.toString());
      await DioClient().post(
        ApiEndPoints.updateFcmToken,
        body: {"fcm_token": token},
      );
      debugPrint("FCM token saved on this login");
    } catch (e) {
      debugPrint("FCM token sync failed: $e");
    }
  }

  static Map<String, dynamic> getEffectiveData(Map<String, dynamic> data) {
    if (data.containsKey('data')) {
      final nested = data['data'];
      if (nested is Map) {
        return Map<String, dynamic>.from(nested);
      } else if (nested is String) {
        try {
          final decoded = jsonDecode(nested);
          if (decoded is Map) {
            return Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }
    }
    return data;
  }

  /// Call this in `main()` after Firebase.initializeApp()
  Future<void> setNotifications() async {
    // Init notifications
    await _initLocalNotifications();

    // Request permissions
    NotificationSettings settings = await FirebaseMessaging.instance
        .requestPermission(alert: true, badge: true, sound: true);
    print("iOS Notification permission: ${settings.authorizationStatus}");

    // Get FCM token
    String token = await getDeviceToken();
    debugPrint("firebase token received");
    await savename("fcm", token);
    await syncFcmToken(token);

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      debugPrint("FCM token refreshed");
      await savename("fcm", newToken);
      await syncFcmToken(newToken);
    });

    // Background handler
    FirebaseMessaging.onBackgroundMessage(onBackgroundMessage);

    // In-app calls: system call screen events. A failure here must not stop
    // the rest of the notification setup.
    try {
      await CallSystem.init();
    } catch (e) {
      debugPrint('Call system not started: $e');
    }

    // Foreground messages
    FirebaseMessaging.onMessage.listen((message) async {
      // Call pushes carry an order_id but are never a new order or a plain
      // notification: handle them first and stop.
      if (handleCallPush(message.data, foreground: true)) return;
      final effectiveData = getEffectiveData(message.data);
      final String? notificationType = effectiveData['type']?.toString();

      // Delivery updates after pickup: no local notification, sound or
      // pop-up. They are in the notification log; just refresh the lists.
      if (isSilentPush(message.data) || isSilentPush(effectiveData)) {
        incrementNotiCount();
        await _storeNotificationData(message.data);
        await refreshHomeUI();
        return;
      }

      if (notificationType == orderChatType) {
        // The order's driver wrote. It carries an order_id but is not a new
        // order: never ring. If that chat is open, just refresh it.
        final open = OrderDriverChat.refreshIfOpen(
          effectiveData['order_id']?.toString() ?? '',
          'driver',
        );
        if (!open) {
          try {
            await showNotification(message);
          } catch (e) {
            print("Error presenting notification: $e");
          }
          await _storeNotificationData(message.data);
        }
        return;
      }

      final String title = message.notification?.title ?? '';
      final String body = message.notification?.body ?? '';

      final orderData = _extractOrderData(message.data, notificationBody: body);
      final String? orderId = orderData['orderId'];
      final String? orderNumber = orderData['orderNumber'];
      final bool hasOrderInfo = (orderId != null && orderId.isNotEmpty) || (orderNumber != null && orderNumber.isNotEmpty);

      // A pre-order reminder carries an order_id but is not a new order.
      final bool isPreorderReminder = notificationType == preorderReminderType;
      // A cancelled booking also carries an order_id, but must not ring as
      // a new order: it only refreshes the lists.
      final bool isBookingCancelled =
          notificationType == serviceBookingCancelledType;
      // A customer's cancellation comes with type "other_order_request" (the
      // same as a new order) and the title "Order Cancelled!", so it rang a
      // "New order!" popup for an order that no longer exists (phone test,
      // 1 Dec 2026, ORD-001588/1589). Treated as a cancellation: it only
      // refreshes the lists.
      final bool isOrderCancelled = isCancellationPush(
        title: title,
        body: body,
        status: effectiveData['status'] ?? effectiveData['order_status'],
      );
      // Kitchen "preparation started" / "ready" pushes (type
      // other_order_request) are updates, not new orders: they rang
      // "New order!" for accepted orders (phone test, 1 Dec, ORD-001593).
      final bool isOrderRequestType = !isPreorderReminder &&
                                      !isBookingCancelled &&
                                      !isOrderCancelled &&
                                      notificationType != adminMessageType &&
                                      isNewOrderPush(
                                        type: notificationType,
                                        title: title,
                                        body: body,
                                        status: effectiveData['status'] ??
                                            effectiveData['order_status'],
                                        hasOrderInfo: hasOrderInfo,
                                      );

      if (message.data.containsKey('data')) {
        streamCtlr.sink.add(message.data['data'].toString());
      }
      if (message.data.containsKey('notification')) {
        streamCtlr.sink.add(message.data['notification'].toString());
      }

      try {
        if (message.notification != null) {
          titleCtlr.sink.add(message.notification!.title ?? "");
          bodyCtlr.sink.add(message.notification!.body ?? "");
          print("Message received foreground: ${message.notification!.title}");
          incrementNotiCount();

          await showNotification(message);
        } else if (message.data.isNotEmpty) {
          print("Message received data foreground: ${message.data.toString()}");
          await showNotification(message);
        }
      } catch (e) {
        print("Error presenting notification: $e");
      }

      // Store notification data
      await _storeNotificationData(message.data);

      print(
        "Foreground notification type: $notificationType, data empty: ${message.data.isEmpty}",
      );

      if (isPreorderReminder || isBookingCancelled || isOrderCancelled) {
        await refreshHomeUI();
      } else if (isOrderRequestType) {
        // Refresh Home UI & Show In-App Dialog Alert in real-time
        await refreshHomeUI();
        showInAppNewOrderAlert(message.data, notificationBody: body);
      } else {
        // For other types, refresh Home UI if app is in foreground
        print(
          "Refreshing Home UI - type: $notificationType",
        );
        if (notificationType == "other_order_request" ||
            notificationType == "new_order_request") {
          await refreshHomeUI();
        }
      }
    });

    // Terminated state - Check if app was opened from notification
    FirebaseMessaging.instance.getInitialMessage().then((message) async {
      if (message != null &&
          message.data.isNotEmpty &&
          !_isCallPush(message.data)) {
        print("App opened from terminated state");
        await savename("pending_notification", "1");
        // Store notification data for later use
        await _storeNotificationData(message.data);
        // Cancel any local notifications that might be showing
        await flutterLocalNotificationsPlugin.cancelAll();
        // Wait for app to be fully initialized before navigating
        Future.delayed(const Duration(milliseconds: 1000), () async {
          // Navigate and parse order data if present, regardless of type
          await navigateToAcceptOrderIfLoggedIn(notificationData: message.data);
        });
      }
    });

    // Background (app in background but opened by notification)
    FirebaseMessaging.onMessageOpenedApp.listen((message) async {
      print("App opened from background");
      // Cancel any local notifications that might be showing
      await flutterLocalNotificationsPlugin.cancelAll();
      // Navigate and parse order data if present, regardless of type
      if (message.data.isNotEmpty && !_isCallPush(message.data)) {
        navigateToAcceptOrderIfLoggedIn(notificationData: message.data);
      }
    });
  }

  /// Initialize Local Notifications (Android + iOS)
  Future<void> _initLocalNotifications() async {
    // Handle notification tap when app is opened from notification
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Delete existing channel if it exists (Android 8.0+ channels are immutable)
    // This ensures the channel is recreated with the correct sound settings
    final androidImplementation = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation != null) {
      try {
        await androidImplementation.deleteNotificationChannel(
          'default_channel_id',
        );
        // Wait a bit to ensure channel is fully deleted before recreating
        await Future.delayed(const Duration(milliseconds: 100));
      } catch (e) {
        print("Error deleting notification channel: $e");
      }
    }

    // Create Android notification channel with custom sound for order_request
    const AndroidNotificationChannel orderRequestChannel =
        AndroidNotificationChannel(
          'default_channel_id',
          'default_channel',
          description: 'Default notification channel',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          sound: RawResourceAndroidNotificationSound('notification_ring'),
          enableLights: true,
        );

    // Create a separate channel for default sounds (non-order_request notifications)
    const AndroidNotificationChannel defaultSoundChannel =
        AndroidNotificationChannel(
          'default_sound_channel_id',
          'default_sound_channel',
          description: 'Default sound notification channel',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
          // No custom sound - will use default system sound
          enableLights: true,
        );

    try {
      final androidImplementation = flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();

      if (androidImplementation != null) {
        // Delete default sound channel if exists
        try {
          await androidImplementation.deleteNotificationChannel(
            'default_sound_channel_id',
          );
          await Future.delayed(const Duration(milliseconds: 50));
        } catch (e) {
          // Ignore if channel doesn't exist
        }

        // Create both channels
        await androidImplementation.createNotificationChannel(
          orderRequestChannel,
        );
        await androidImplementation.createNotificationChannel(
          defaultSoundChannel,
        );
        print(
          "Notification channels created: order_request (custom sound) and default (system sound)",
        );
      }
    } catch (e) {
      print("Error creating notification channels: $e");
    }

    // Important for iOS: show notifications in foreground
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  /// Check if user is logged in
  static Future<bool> isUserLoggedIn() async {
    final loginStatus = await getSavedObject("loginStatus");
    final token = await getSavedObject("token");
    return loginStatus == "true" &&
        token != null &&
        token.toString().isNotEmpty;
  }

  /// Refresh Home UI by updating HomeController
  static Future<void> refreshHomeUI() async {
    print("=== refreshHomeUI called ===");
    try {
      final isLoggedIn = await isUserLoggedIn();
      print("User logged in: $isLoggedIn");
      print("Get.context is null: ${Get.context == null}");

      if (!isLoggedIn) {
        print("User not logged in, skipping Home refresh");
        return;
      }

      // Try to find and update HomeController if it exists
      try {
        if (Get.isRegistered<HomeController>()) {
          final homeController = Get.find<HomeController>();
          homeController.triggerFullRefresh();
          if (Get.context != null) {
            await homeController.refreshHomeData(Get.context!);
          }
        }
      } catch (e) {
        print("Error refreshing Home UI: $e");
        print("Stack trace: ${StackTrace.current}");
      }
    } catch (e) {
      print("Error in refreshHomeUI: $e");
      print("Stack trace: ${StackTrace.current}");
    }
    print("=== refreshHomeUI completed ===");
  }

  /// Navigate to AcceptOrder only if user is logged in and notification data is not empty
  static Future<void> navigateToAcceptOrderIfLoggedIn({
    Map<String, dynamic>? notificationData,
  }) async {
    // Check if notification data is empty or null
    if (notificationData == null || notificationData.isEmpty) {
      print("Notification data is empty, skipping AcceptOrder navigation");
      return;
    }

    // Pre-order reminder: open that order's details.
    final effective = getEffectiveData(notificationData);
    if (effective['type']?.toString() == orderChatType) {
      final orderId = effective['order_id']?.toString() ?? '';
      if (orderId.isEmpty || !await isUserLoggedIn()) return;
      Future.delayed(const Duration(milliseconds: 300), () {
        if (Get.context == null) return;
        OrderDriverChat.open(orderId, 'driver',
            orderCode: effective['order_code']?.toString());
      });
      return;
    }
    if (effective['type']?.toString() == adminMessageType) {
      final orderId = effective['order_id']?.toString() ?? '';
      if (orderId.isEmpty || !await isUserLoggedIn()) return;
      Future.delayed(const Duration(milliseconds: 300), () {
        if (Get.context == null) return;
        SupportChat.open(orderId);
      });
      return;
    }
    // Other sections open their own order screen below: Home() is the
    // restaurant / grocery one, and a pharmacy's reminder opened it.
    final reminderSection = VendorAppTypeX.fromStorage(
      (await getSavedObject(VendorAppRouter.storageKey))?.toString(),
    );
    if (effective['type']?.toString() == preorderReminderType &&
        reminderSection == VendorAppType.groceryRestaurant) {
      final orderId = effective['order_id']?.toString() ?? '';
      if (orderId.isEmpty || !await isUserLoggedIn()) return;
      Future.delayed(const Duration(milliseconds: 300), () {
        if (Get.context == null) return;
        openOverHome(
          () => Home(),
          () => VendorOrderDetails(orderId: orderId),
        );
      });
      return;
    }

    // Cancel any active notifications when navigating
    // await flutterLocalNotificationsPlugin.cancelAll();

    final isLoggedIn = await isUserLoggedIn();
    if (isLoggedIn) {
      Future.delayed(const Duration(milliseconds: 300), () async {
        if (Get.context != null) {
          // Extract and map notification data
          final orderData = _extractOrderData(notificationData);
          final statusIdStr = orderData['statusId'];
          String targetTab = "Pending";
          if (statusIdStr != null) {
            final statusId = int.tryParse(statusIdStr);
            if (statusId == 2)
              targetTab = "Accepted";
            else if (statusId == 3)
              targetTab = "Preparing";
            else if (statusId == 4)
              targetTab = "Ready";
            else if (statusId == 8)
              targetTab = "On Going";
            else if (statusId == 9)
              targetTab = "Delivered";
            else if (statusId == 10)
              targetTab = "Cancelled";
          }

          // Pharmacy, water and service vendors go to their own section:
          // Home() is the restaurant / grocery one, so a pharmacy's "View
          // order" opened restaurant screens with an empty order (V-B12).
          final appType = VendorAppTypeX.fromStorage(
            (await getSavedObject(VendorAppRouter.storageKey))?.toString(),
          );
          // "View order" only went to the home; open the order itself
          // (VA-15 grocery and water, VA-21 pharmacy).
          final openOrderId = (orderData['orderId'] ?? '').trim();
          if (appType != VendorAppType.groceryRestaurant) {
            await VendorAppRouter.goToSelectedApp(type: appType);
            if (appType == VendorAppType.pharmacy) {
              final orderIdNum = int.tryParse(openOrderId);
              final prescriptionIdNum = int.tryParse(
                getEffectiveData(notificationData!)['prescription_id']
                        ?.toString() ??
                    '',
              );
              if (orderIdNum != null || prescriptionIdNum != null) {
                Future.delayed(const Duration(milliseconds: 300), () {
                  final ctx = Get.context;
                  if (ctx == null) return;
                  PharmacyOrderDetailsScreen.openById(
                    ctx,
                    orderId: orderIdNum,
                    prescriptionId: prescriptionIdNum,
                  );
                });
              }
            }
            // Service booking (#168): open the booking itself; the screen
            // loads it from serviceBookingDetail with only the id.
            final bookingId = (getEffectiveData(notificationData!)['booking_id']
                        ?.toString() ??
                    openOrderId)
                .trim();
            if (appType == VendorAppType.homeCleaning &&
                int.tryParse(bookingId) != null) {
              Future.delayed(const Duration(milliseconds: 300), () {
                if (Get.context == null) return;
                Get.to(
                  () => BookingDetailsView(
                    booking: CleaningBooking.fromJson({'id': bookingId}),
                  ),
                );
              });
            }
            if (appType == VendorAppType.water && openOrderId.isNotEmpty) {
              Future.delayed(const Duration(milliseconds: 300), () {
                if (Get.context == null) return;
                Get.to(
                  () => OrderDetailsView(
                    // Only the id is known here; the screen loads the order.
                    order: HomeOrder(
                      customerName: '',
                      orderType: '',
                      orderId: orderData['orderNumber'] ?? '',
                      timeAgo: '',
                      itemLabel: '',
                      paymentLabel: '',
                      isDelivery: true,
                      isOnlinePayment: false,
                      rawId: openOrderId,
                    ),
                    orderId: openOrderId,
                  ),
                );
              });
            }
            return;
          }
          if (Get.isRegistered<HomeController>()) {
            Get.find<HomeController>().targetOrderStatusTab = targetTab;
          } else {
            Get.put(HomeController(), permanent: true).targetOrderStatusTab =
                targetTab;
          }
          if (openOrderId.isEmpty) {
            Get.offAll(() => Home());
          } else {
            openOverHome(
              () => Home(),
              () => VendorOrderDetails(orderId: openOrderId),
            );
          }
        }
      });
    } else {
      print("User not logged in, skipping AcceptOrder navigation");
    }
  }

  /// Extract order data from notification payload
  /// Maps various possible key names to standard field names
  static Map<String, String?> _extractOrderData(Map<String, dynamic>? data, {String? notificationBody}) {
    if (data == null || data.isEmpty) {
      if (notificationBody != null && notificationBody.isNotEmpty) {
        final orderNumber = extractOrderCodeFromText(notificationBody);
        if (orderNumber != null) {
          return {'orderNumber': orderNumber};
        }
      }
      return {};
    }

    final effectiveData = getEffectiveData(data);

    // Helper function to safely get string value from various key names
    String? getValue(List<String> possibleKeys) {
      for (var key in possibleKeys) {
        if (effectiveData.containsKey(key) && effectiveData[key] != null) {
          return effectiveData[key].toString();
        }
      }
      return null;
    }

    // Extract order ID
    final orderId = getValue(['order_id']);

    // Extract request ID
    final requestId = getValue(['request_id']);

    // Extract order number/code
    var orderNumber = getValue(['order_code', 'order_number']);
    // A booking push carries its code only in the text ("New booking
    // #HCVRQZLW received."); without this the popup showed "ORD-001557".
    if ((orderNumber == null || orderNumber.isEmpty) &&
        effectiveData['is_booking']?.toString() == '1') {
      orderNumber = bookingCodeFromText(notificationBody);
    }
    if (orderNumber == null || orderNumber.isEmpty) {
      orderNumber = getValue(['order_id']);
    }
    if (orderNumber == null || orderNumber.isEmpty) {
      orderNumber = extractOrderCodeFromText(notificationBody);
    }

    // Extract order date
    final orderDate = getValue(['order_created_at_formatted']);

    // Extract restaurant/vendor name
    final restaurantName = getValue(['vendor_name']);

    // Extract restaurant/vendor address
    final restaurantAddress = getValue(['vendor_address']);

    // Extract restaurant/vendor image
    final restaurantImage = getValue(['vendor_image']);

    // Extract amount
    String? amount = getValue(['total_delivery_amount']);
    // Add currency if amount exists and doesn't already have it
    if (amount != null &&
        amount.isNotEmpty &&
        !amount.toUpperCase().contains('MRU')) {
      amount = '$amount MRU';
    }

    // Extract phone number
    final phoneNumber = getValue(['vendor_mobile']);

    // Extract country code
    final countryCode = getValue(['vendor_country_code']);

    // Extract latitude
    final latitude = getValue(['vendor_latitude']);

    // Extract longitude
    final longitude = getValue(['vendor_longitude']);

    // Extract order status
    final statusId = getValue(['order_status', 'status']);

    return {
      'orderId': orderId,
      'requestId': requestId,
      'orderNumber': orderNumber,
      'orderDate': orderDate,
      'restaurantName': restaurantName,
      'restaurantAddress': restaurantAddress,
      'restaurantImage': restaurantImage,
      'amount': amount,
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
      'latitude': latitude,
      'longitude': longitude,
      'statusId': statusId,
    };
  }

  /// Handle local notification tap
  static void _onNotificationTap(NotificationResponse response) {
    print("Local notification tapped: ${response.payload}");

    // Cancel/dismiss the notification from the phone's notification tray
    if (response.id != null) {
      flutterLocalNotificationsPlugin.cancel(response.id!);
    } else {
      // If ID is null, cancel all notifications (fallback)
      flutterLocalNotificationsPlugin.cancelAll();
    }

    // Navigate to AcceptOrder when local notification is tapped (only if logged in)
    // Note: payload might contain JSON string, parse it if needed
    Map<String, dynamic>? notificationData;
    if (response.payload != null && response.payload!.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.payload!);
        if (decoded is Map &&
            decoded['type']?.toString() == preorderReminderType) {
          navigateToAcceptOrderIfLoggedIn(
            notificationData: Map<String, dynamic>.from(decoded),
          );
          return;
        }
        // If payload is JSON string, parse it
        notificationData = <String, dynamic>{};
        // For now, we'll try to get data from stored notification if available
        // In a real scenario, you might want to store the last notification data
      } catch (e) {
        print("Error parsing notification payload: $e");
      }
    }
    navigateToAcceptOrderIfLoggedIn(notificationData: notificationData);
  }

  /// Retrieve stored notification data
  static Future<Map<String, dynamic>?> _getStoredNotificationData() async {
    try {
      final hasData = await getSavedObject("has_noti_data");
      if (hasData != "1") {
        return null;
      }

      // Common notification data keys to retrieve
      final keys = [
        'type', // Include type key for notification handling
        'order_id', 'request_id', 'prescription_id',
        'order_code',
        'order_created_at_formatted',
        'vendor_name',
        'vendor_address',
        'vendor_image',
        'total_delivery_amount',
        'vendor_mobile',
        'vendor_country_code',
        'vendor_latitude',
        'vendor_longitude',
      ];

      Map<String, dynamic> storedData = {};
      for (var key in keys) {
        final value = await getSavedObject("noti_data_$key");
        if (value != null && value.toString().isNotEmpty) {
          storedData[key] = value;
        }
      }

      // Clear stored data after retrieval
      await savename("has_noti_data", "0");
      for (var key in keys) {
        await savename("noti_data_$key", "");
      }

      return storedData.isNotEmpty ? storedData : null;
    } catch (e) {
      print("Error retrieving stored notification data: $e");
      return null;
    }
  }

  /// Show in-app alert dialog for a new order request when app is in foreground
  /// Rings until the vendor responds to a new order (or 2 minutes pass), so
  /// orders are not missed in a busy kitchen or shop (V2_DECISIONS §17).
  static final AudioPlayer _alarm = AudioPlayer()..audioCache = AudioCache(prefix: 'lib/assets/');
  static Timer? _alarmTimeout;

  static Future<void> _startAlarm() async {
    try {
      await _alarm.setReleaseMode(ReleaseMode.loop);
      await _alarm.play(AssetSource('sounds/notification_ring.mp3'));
      _alarmTimeout?.cancel();
      _alarmTimeout = Timer(const Duration(minutes: 2), _stopAlarm);
    } catch (_) {}
  }

  static void _stopAlarm() {
    _alarmTimeout?.cancel();
    try {
      _alarm.stop();
    } catch (_) {}
  }

  static String _t(String key) {
    const words = {
      'title': {'en': 'New order!', 'fr': 'Nouvelle commande !', 'ar': 'طلب جديد!'},
      'received': {'en': 'Order', 'fr': 'Commande', 'ar': 'الطلب'},
      'total': {'en': 'Total', 'fr': 'Total', 'ar': 'المجموع'},
      'dismiss': {'en': 'Later', 'fr': 'Plus tard', 'ar': 'لاحقًا'},
      'view': {'en': 'View order', 'fr': 'Voir la commande', 'ar': 'عرض الطلب'},
      'titleBooking': {'en': 'New booking!', 'fr': 'Nouvelle réservation !', 'ar': 'حجز جديد!'},
      'receivedBooking': {'en': 'Booking', 'fr': 'Réservation', 'ar': 'الحجز'},
      'viewBooking': {'en': 'View booking', 'fr': 'Voir la réservation', 'ar': 'عرض الحجز'},
    };
    final code = LocalizationService.currentLanguageCode;
    return words[key]?[code] ?? words[key]?['en'] ?? key;
  }

  /// Orders shown in the open new-order popup, newest last. One popup at a
  /// time: each order used to open its own dialog, so they stacked and
  /// "Later" closed only the top one (test day V-B7).
  static final ValueNotifier<List<({String number, String amount, Map<String, dynamic> data})>>
      _alertOrders = ValueNotifier(const []);

  /// Order ids a new-order popup was already shown for, from a push or from
  /// the home's poll, so the same order never rings twice.
  static final Set<String> alertedOrderIds = <String>{};

  static void showInAppNewOrderAlert(Map<String, dynamic> notificationData, {String? notificationBody}) {
    if (Get.context == null) return;

    final orderData = _extractOrderData(notificationData, notificationBody: notificationBody);
    final alertedId = orderData['orderId'];
    if (alertedId != null && alertedId.isNotEmpty) {
      alertedOrderIds.add(alertedId);
    }
    _startAlarm();
    final orderNumber = orderData['orderNumber'] ?? orderData['orderId'] ?? '';
    final formattedOrderNumber = orderNumber.isNotEmpty ? cleanOrderNumber(orderNumber) : 'New';
    final amount = orderData['amount'] ?? '';

    final alreadyOpen = _alertOrders.value.isNotEmpty;
    _alertOrders.value = [
      ..._alertOrders.value.where((o) => o.number != formattedOrderNumber),
      (number: formattedOrderNumber, amount: amount, data: notificationData),
    ];
    if (alreadyOpen) return;

    showDialog(
      context: Get.context!,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return ValueListenableBuilder(
          valueListenable: _alertOrders,
          builder: (context, orders, _) {
            if (orders.isEmpty) return const SizedBox.shrink();
            return _newOrderDialog(context, orders);
          },
        );
      },
    ).whenComplete(() => _alertOrders.value = const []);
  }

  static Widget _newOrderDialog(
    BuildContext context,
    List<({String number, String amount, Map<String, dynamic> data})> orders,
  ) {
    final latest = orders.last;
    // A service booking (backend #168, is_booking 1) says booking, not order.
    final latestData = getEffectiveData(latest.data);
    final isBooking = latestData['is_booking']?.toString() == '1' ||
        latestData['type']?.toString() == newServiceBookingType;
    String tr(String key) => _t(isBooking ? '${key}Booking' : key);
    final formattedOrderNumber = orders.map((o) => o.number).join(', ');
    final amount = orders.length == 1 ? latest.amount : '';
    final notificationData = latest.data;
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.notifications_active,
                      color: Colors.red,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr('title'),
                        style: appFont('Rubik', 
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  "${tr('received')} ${isolated(formattedOrderNumber)}",
                  style: appFont('Rubik', fontSize: 15, color: Colors.black87),
                ),
                if (amount.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    "${_t('total')}: $amount",
                    style: appFont('Rubik', 
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        _stopAlarm();
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        _t('dismiss'),
                        style: appFont('Rubik', 
                          color: Colors.grey,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        _stopAlarm();
                        Navigator.of(context).pop();
                        // Navigate to AcceptOrder / Home Pending tab
                        navigateToAcceptOrderIfLoggedIn(
                          notificationData: notificationData,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                      child: Text(
                        tr('view'),
                        style: appFont('Rubik', 
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
  }

  /// Check for pending notification and navigate if needed
  /// Call this method from Home screen or after app is fully loaded
  static Future<void> checkPendingNotification() async {
    final pendingNoti = await getSavedObject("pending_notification");
    if (pendingNoti == "1") {
      await savename("pending_notification", "0");
      // Try to get stored notification data if available
      final storedData = await _getStoredNotificationData();
      if (storedData != null && storedData.isNotEmpty) {
        final String? notificationType = storedData['type']?.toString();
        final bool isOrderRequestType =
            notificationType == 'order_request' ||
            notificationType == 'new_order_request' ||
            notificationType == 'other_order_request' ||
            notificationType == preorderReminderType ||
            notificationType == adminMessageType ||
            prescriptionPushTypes.contains(notificationType);
        if (isOrderRequestType) {
          await navigateToAcceptOrderIfLoggedIn(notificationData: storedData);
        } else {
          // For other types, refresh Home UI
          await refreshHomeUI();
        }
      }
    }
  }

  /// Get FCM Token
  Future<String> getDeviceToken() async {
    try {
      FirebaseMessaging firebaseMessage = FirebaseMessaging.instance;
      deviceToken = await firebaseMessage.getToken();
      return (deviceToken == null) ? "" : deviceToken!;
    } catch (e) {
      print("Error getting device token: $e");
      return "";
    }
  }

  /// Show notification on both Android & iOS
  static Future<void> showNotification(RemoteMessage payload) async {
    final effectiveData = getEffectiveData(payload.data);
    String? notificationType = effectiveData['type']?.toString();

    String title = payload.notification?.title ?? 'New Notification';
    String body = payload.notification?.body ?? '';

    final orderData = _extractOrderData(payload.data, notificationBody: body);
    final String? orderId = orderData['orderId'];
    final String? orderNumberVal = orderData['orderNumber'];
    final bool hasOrderInfo = (orderId != null && orderId.isNotEmpty) || (orderNumberVal != null && orderNumberVal.isNotEmpty);

    final bool isPreorderReminder = notificationType == preorderReminderType;
    // Status updates (cancel, kitchen Prepare / Ready) keep the server's text
    // and the normal sound; they were rewritten as "A new order!" with the
    // new-order ring.
    final bool isOrderRequest = !isPreorderReminder &&
        notificationType != adminMessageType &&
        notificationType != orderChatType &&
        notificationType != serviceBookingCancelledType &&
        isNewOrderPush(
          type: notificationType,
          title: title,
          body: body,
          status: effectiveData['status'] ?? effectiveData['order_status'],
          hasOrderInfo: hasOrderInfo,
        );
    String? payloadJson;
    if (isPreorderReminder) {
      // The server sends English text; show it in the app's language.
      try {
        final code = effectiveData['order_code']?.toString() ?? '';
        final at = parseServerTime(effectiveData['scheduled_for']);
        title = S.current.preorderReminderTitle;
        if (at != null) {
          body = S.current.preorderReminderBody(code, formatPreorderTime(at));
        }
      } catch (_) {}
      payloadJson = jsonEncode(effectiveData);
    }

    if (isOrderRequest) {
      var orderNumber = orderNumberVal ?? orderId ?? '';
      // A service booking says "New booking!", like the in-app popup (HS-15).
      final isBooking = effectiveData['is_booking']?.toString() == '1' ||
          notificationType == newServiceBookingType;
      String tr(String key) => _t(isBooking ? '${key}Booking' : key);
      // In the app language (was English only).
      title = tr('title');
      if (orderNumber.isNotEmpty) {
        final formattedOrderNumber = cleanOrderNumber(orderNumber);
        body = '${tr('received')} $formattedOrderNumber';
      } else {
        body = tr('title');
      }
    }

    print("=== Notification Debug ===");
    print("Full payload.data: ${payload.data}");
    print("Notification type found: $notificationType");
    print("isOrderRequest: $isOrderRequest");
    print("=========================");

    // Use custom sound only if type is 'order_request'
    AndroidNotificationDetails androidDetails;
    DarwinNotificationDetails iOSDetails;

    if (isOrderRequest) {
      // Use custom notification_ring sound only for order_request type
      androidDetails = AndroidNotificationDetails(
        'default_channel_id', // Channel with custom sound
        'default_channel',
        channelDescription: 'Default notification channel',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
        playSound: true,
        enableVibration: true,
        sound: const RawResourceAndroidNotificationSound('notification_ring'),
        enableLights: true,
        color: const Color.fromARGB(255, 255, 0, 0),
      );

      iOSDetails = const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'notification_ring.caf',
      );
    } else {
      // Use default system sound channel for all other types (or when data is empty)
      androidDetails = AndroidNotificationDetails(
        'default_sound_channel_id', // Separate channel without custom sound
        'default_sound_channel',
        channelDescription: 'Default sound notification channel',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
        playSound: true,
        enableVibration: true,
        // No custom sound - will use default system sound from channel
        enableLights: true,
        color: const Color.fromARGB(255, 255, 0, 0),
      );

      iOSDetails = const DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        // No custom sound - will use default system sound
      );
    }

    final NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    try {
      await flutterLocalNotificationsPlugin.show(
        0,
        title,
        body,
        platformChannelSpecifics,
        payload: payloadJson,
      );
      if (isOrderRequest) {
        print(
          "✓ Foreground notification shown with CUSTOM sound (notification_ring) - type: $notificationType",
        );
      } else {
        print(
          "✓ Foreground notification shown with DEFAULT system sound - type: ${notificationType ?? 'null'}",
        );
      }
    } catch (e) {
      print("Error showing notification: $e");
      // Fallback: use default system sound
      try {
        final AndroidNotificationDetails fallbackAndroidDetails =
            AndroidNotificationDetails(
              'default_channel_id',
              'default_channel',
              channelDescription: 'Default notification channel',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              enableVibration: true,
              // No custom sound - will use default system sound
            );

        const DarwinNotificationDetails fallbackIOSDetails =
            DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
              // No custom sound - will use default system sound
            );

        final NotificationDetails fallbackDetails = NotificationDetails(
          android: fallbackAndroidDetails,
          iOS: fallbackIOSDetails,
        );

        await flutterLocalNotificationsPlugin.show(
          0,
          title,
          body,
          fallbackDetails,
          payload: payloadJson,
        );
        print(
          "Foreground notification shown with default system sound (fallback)",
        );
      } catch (fallbackError) {
        print("Error showing notification with fallback: $fallbackError");
      }
    }
  }

  void dispose() {
    streamCtlr.close();
    bodyCtlr.close();
    titleCtlr.close();
  }

  void incrementNotiCount() async {
    await savename("noti_count", "1");
  }
}
