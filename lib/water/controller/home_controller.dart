import 'package:saimpex_vendor/water/core/water_api.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/controller/chat_controller.dart';
import 'package:saimpex_vendor/model/home_model.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:saimpex_vendor/water/controller/account_controller.dart';
import 'package:saimpex_vendor/water/model/home_order.dart';
import 'package:saimpex_vendor/generated/l10n.dart';

class WaterHomeController extends GetxController {
  bool isStoreOpen = true;
  int selectedTabIndex = 0;
  int selectedFilterIndex = 0;
  int bottomNavIndex = 0;
  bool isLoading = false;

  /// Set when the last home load failed (shown with Retry instead of the
  /// "no orders" text); null after a successful load.
  String? homeError;
  final searchController = TextEditingController();

  HomeModel? homeData;
  Map<String, dynamic>? rawSummary;
  Map<String, dynamic>? rawVendor;
  Map<String, dynamic>? rawScreen;

  // Filter labels are index-based (see filteredOrders /
  // filteredSubscriptionOrders); they are localised at read time.
  List<String> get filters => [
    S.current.waterNewOrders,
    S.current.accepted,
    S.current.preparing,
    S.current.ready,
    S.current.delivered,
    S.current.cancelled,
  ];

  List<String> get subscriptionFilters => [
    S.current.waterNewOrders,
    S.current.activeLabel,
    S.current.waterPaused,
    S.current.cancelled,
  ];

  int unreadChatCount = 0;
  List<HomeOrder> orders = [];
  List<SubscriptionOrder> subscriptionOrders = [];

  @override
  void onInit() {
    super.onInit();
    // Gas vendors share these screens; hide stock and subscriptions for them.
    WaterApi.loadIsGas().then((_) => update());
    searchController.addListener(_onSearchChanged);
    fetchHome();
    fetchUnreadChatCount();
  }

  void _onSearchChanged() {
    update();
  }

  /// Figma home card 1: "Today's Orders" (GET home `summary.today_orders`).
  String get todayOrdersCount => rawSummary?['today_orders']?.toString() ?? '-';

  /// Figma home card 2: "Today's Deliveries". The home API has no such count,
  /// so it is today's total from `waterDeliveryCalendar` (`stats.total`).
  /// '-' until it loads or if the call fails. Not used for gas.
  String todayDeliveriesCount = '-';

  Future<void> fetchTodayDeliveries() async {
    if (WaterApi.isGas) return;
    try {
      final n = mauritaniaNow();
      final day = '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
      final res = await DioClient().get(ApiEndPoints.waterDeliveryCalendar,
          query: {'from': day, 'to': day, 'date': day});
      final body = res.data;
      final data = body is Map ? body['data'] : null;
      final stats = data is Map ? data['stats'] : null;
      final total = stats is Map ? stats['total'] : null;
      todayDeliveriesCount = WaterApi.isOk(body) && total != null ? total.toString() : '-';
    } catch (_) {
      todayDeliveriesCount = '-';
    }
    update();
  }

  String get newOrdersCount {
    final v =
        rawSummary?['pending_orders_count'] ??
        rawSummary?['new_orders'] ??
        rawSummary?['pending_orders'];
    if (v != null) return v.toString();
    final count = orders
        .where((o) => o.status == HomeOrderStatus.newOrder)
        .length;
    return count.toString();
  }

  String get subscriptionOrdersCount {
    final v =
        rawSummary?['subscription_orders_count'] ??
        rawSummary?['subscriptions'] ??
        rawSummary?['subscription_orders'];
    if (v != null) return v.toString();
    return subscriptionOrders.length.toString();
  }

  String get preparingOrdersCount {
    final v =
        rawSummary?['processed_orders_count'] ??
        rawSummary?['preparing_orders_count'] ??
        rawSummary?['preparing'];
    if (v != null) return v.toString();
    final count = orders
        .where((o) => o.status == HomeOrderStatus.preparing)
        .length;
    return count.toString();
  }

  String get readyOrdersCount {
    final v =
        rawSummary?['ready_orders_count'] ??
        rawSummary?['ready_orders'] ??
        rawSummary?['ready'];
    if (v != null) return v.toString();
    final count = orders.where((o) => o.status == HomeOrderStatus.ready).length;
    return count.toString();
  }

  String get totalOrdersValue {
    final v =
        rawSummary?['total_orders'] ??
        rawSummary?['today_orders'] ??
        homeData?.data?.summary?.totalOrders ??
        homeData?.data?.summary?.todayOrders;
    if (v != null) return v.toString();
    return orders.length.toString();
  }

  String get completedOrdersValue {
    final v =
        rawSummary?['completed_orders_count'] ??
        rawSummary?['completed_orders'] ??
        homeData?.data?.summary?.completedOrdersCount;
    if (v != null) return v.toString();
    final count = orders
        .where((o) => o.status == HomeOrderStatus.delivered)
        .length;
    return count.toString();
  }

  /// Revenue of delivered orders. GET home sends it in
  /// `screen.kpis.revenue` / `screen.at_a_glance.revenue` (backend
  /// VendorScreenData: sum of `total` for status 9); `summary` has only
  /// counts, so the tile always read 0 (retest W-13).
  String get revenueValue {
    final kpis = rawScreen?['kpis'];
    final glance = rawScreen?['at_a_glance'];
    final v =
        rawSummary?['revenue'] ??
        (kpis is Map ? kpis['revenue'] : null) ??
        (glance is Map ? glance['revenue'] : null) ??
        rawScreen?['revenue'];
    final n = num.tryParse(v?.toString() ?? '');
    if (n == null) return '0';
    return n == n.roundToDouble() ? n.round().toString() : n.toStringAsFixed(2);
  }

  /// Today's hours from home screen.welcome; null when the server sends
  /// none (it fell back to 08:00 - 22:00).
  ///
  /// Backend VendorScreenData::todayHours sends `is_open_24h` and `timings`
  /// as a list of `{open_time, close_time}` slots ("HH:mm"). The list was
  /// printed as is ("[{open_time: 00:00, close_time: 23:59}]", device
  /// 5 Nov); it is now formatted.
  String? get storeTimings {
    final welcome = rawScreen?['welcome'];
    if (welcome is Map) {
      final is24 = welcome['is_open_24h'];
      if (is24 == true || is24 == 1 || is24?.toString() == '1') {
        return S.current.waterOpen24Hours;
      }
      final timings = welcome['timings'];
      if (timings is List) {
        final slots = <(String, String)>[];
        for (final t in timings) {
          if (t is! Map) continue;
          final o = t['open_time']?.toString().trim() ?? '';
          final c = t['close_time']?.toString().trim() ?? '';
          if (o.isNotEmpty && c.isNotEmpty) slots.add((o, c));
        }
        if (slots.isNotEmpty) {
          // "Today: 08:00 - 12:00, 14:00 - 22:00" for split hours.
          final rest = slots.skip(1).map((s) => '${s.$1} - ${s.$2}');
          return [
            S.current.waterTodayTimings(slots.first.$1, slots.first.$2),
            ...rest,
          ].join(', ');
        }
      } else if (timings is String &&
          timings.trim().isNotEmpty &&
          timings.trim() != 'null') {
        return timings.trim();
      }
      final open = welcome['opening_time']?.toString().trim();
      final close = welcome['closing_time']?.toString().trim();
      if (open != null &&
          open.isNotEmpty &&
          close != null &&
          close.isNotEmpty) {
        return S.current.waterTodayTimings(open, close);
      }
    }
    return null;
  }

  String get shopName {
    final vendorName =
        homeData?.data?.vendor?.nameEn ??
        rawVendor?['name_en']?.toString() ??
        rawVendor?['name']?.toString() ??
        rawScreen?['welcome']?['name']?.toString() ??
        rawScreen?['welcome']?['shop_name']?.toString();
    if (vendorName != null &&
        vendorName.trim().isNotEmpty &&
        vendorName != 'null') {
      return vendorName.trim();
    }
    return '';
  }

  String get welcomeText {
    if (shopName.isNotEmpty) {
      return S.current.waterWelcomeToShop(shopName);
    }
    return S.current.welcomeToSaimpexVendor;
  }

  /// Membership plan name from GET home `membership`, in the app language
  /// (falls back to another language). Null when the vendor has no plan,
  /// so the home shows no membership card.
  String? get membershipName {
    final m = homeData?.data?.membership;
    if (m == null) return null;
    final lang =
        FlutterLocalization.instance.currentLocale?.languageCode ?? 'en';
    final byLang = switch (lang) {
      'ar' => [m.nameAr, m.nameEn, m.nameFr],
      'fr' => [m.nameFr, m.nameEn, m.nameAr],
      _ => [m.nameEn, m.nameFr, m.nameAr],
    };
    for (final n in byLang) {
      final v = n?.trim() ?? '';
      if (v.isNotEmpty && v != 'null') return v;
    }
    return null;
  }

  /// Days until the membership expires (GET home `membership.expires_in_days`).
  int? get membershipDaysLeft => homeData?.data?.membership?.expiresInDays;

  Future<void> fetchHome({
    String? keyword,
    int limit = 20,
    dynamic orderStatus = '1',
  }) async {
    try {
      isLoading = true;
      homeError = null;
      update();

      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      final queryParams = <String, dynamic>{
        'limit': limit,
        'order_status': orderStatus ?? 'all',
      };
      final searchKey = keyword ?? searchController.text.trim();
      if (searchKey.isNotEmpty) {
        queryParams['keyword'] = searchKey;
      }

      debugPrint('==================== GET WATER HOME ====================');
      debugPrint('Endpoint: ${ApiEndPoints.home}');
      debugPrint('Query: $queryParams');

      final response = await DioClient().get(
        ApiEndPoints.home,
        query: queryParams,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint('========================================================');

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true')) {
        homeData = HomeModel.fromJson(dataMap);
        final d = dataMap['data'];
        if (d is Map) {
          final summaryMap = d['summary'];
          if (summaryMap is Map) {
            rawSummary = Map<String, dynamic>.from(summaryMap);
          }
          fetchTodayDeliveries();
          final vendorMap = d['vendor'];
          if (vendorMap is Map) {
            rawVendor = Map<String, dynamic>.from(vendorMap);
          }
          final screenMap = d['screen'];
          if (screenMap is Map) {
            rawScreen = Map<String, dynamic>.from(screenMap);
            final welcomeMap = rawScreen!['welcome'];
            if (welcomeMap is Map && welcomeMap['is_open'] is bool) {
              isStoreOpen = welcomeMap['is_open'] as bool;
            }
          }

          // Parse subscription orders from API if returned separately
          final subList = d['subscription_orders'] ?? d['subscriptions'];
          if (subList is List) {
            subscriptionOrders = subList
                .whereType<Map>()
                // Online purchases stay `pending_payment` until paid (§6.14).
                .where((e) => e['status']?.toString() != 'pending_payment')
                .map(
                  (e) =>
                      SubscriptionOrder.fromJson(Map<String, dynamic>.from(e)),
                )
                .toList();
          } else {
            subscriptionOrders = [];
          }
        }

        final rawOrders = homeData?.data?.orders?.data ?? [];
        final List<HomeOrder> loadedOrders = [];
        for (final o in rawOrders) {
          final type = (o.type ?? o.rawJson?['order_type'] ?? '')
              .toString()
              .toLowerCase();
          final isSub =
              type.contains('sub') ||
              o.rawJson?['is_subscription'] == 1 ||
              o.rawJson?['is_subscription'] == true ||
              o.rawJson?['is_subscription'] == '1';
          if (isSub) {
            if (o.rawJson != null) {
              subscriptionOrders.add(SubscriptionOrder.fromJson(o.rawJson!));
            }
          } else {
            loadedOrders.add(HomeOrder.fromOrderData(o));
          }
        }
        orders = loadedOrders;
        if (selectedTabIndex == 0) {
          if (selectedFilterIndex == 0) {
            await fetchWaterOrders(limit: 10, status: 1);
          } else if (selectedFilterIndex == 1) {
            await fetchWaterOrders(limit: 10, status: 2);
          } else if (selectedFilterIndex == 2) {
            await fetchWaterOrders(limit: 10, status: 3);
          } else if (selectedFilterIndex == 3) {
            await fetchWaterOrders(limit: 10, status: 4);
          } else if (selectedFilterIndex == 4) {
            await fetchWaterOrders(limit: 10, status: 9);
          } else if (selectedFilterIndex == 5) {
            await fetchWaterOrders(limit: 10, status: 10);
          }
          await fetchWaterSubscriptions(limit: 10, page: 1, status: 'new');
        } else if (selectedTabIndex == 1) {
          if (selectedFilterIndex == 0) {
            await fetchWaterSubscriptions(limit: 10, page: 1, status: 'new');
          } else if (selectedFilterIndex == 1) {
            await fetchWaterSubscriptions(limit: 10, page: 1, status: 'active');
          } else if (selectedFilterIndex == 2) {
            await fetchWaterSubscriptions(limit: 10, page: 1, status: 'paused');
          } else if (selectedFilterIndex == 3) {
            await fetchWaterSubscriptions(
              limit: 10,
              page: 1,
              status: 'cancelled',
            );
          }
        }
      } else {
        homeData = null;
        rawSummary = null;
        rawVendor = null;
        rawScreen = null;
        orders = [];
        subscriptionOrders = [];
        homeError = serverMessage(dataMap) ?? S.current.errorLoadFailed;
      }
    } catch (e) {
      debugPrint(
        '==================== GET WATER HOME ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '==============================================================',
      );
      homeError = friendlyError(e);
      homeData = null;
      rawSummary = null;
      rawVendor = null;
      rawScreen = null;
      orders = [];
      subscriptionOrders = [];
    } finally {
      isLoading = false;
      update();
    }
  }

  Future<void> fetchWaterOrders({int limit = 10, int status = 1}) async {
    try {
      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      final queryParams = <String, dynamic>{'limit': limit, 'status': status};

      debugPrint('==================== GET WATER ORDERS ====================');
      debugPrint('Endpoint: ${ApiEndPoints.getWaterOrders}');
      debugPrint('Query: $queryParams');

      final response = await DioClient().get(
        ApiEndPoints.getWaterOrders,
        query: queryParams,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint('========================================================');

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true')) {
        List rawList = [];
        final d = dataMap['data'];
        if (d is Map) {
          final ord = d['orders'];
          if (ord is Map && ord['data'] is List) {
            rawList = ord['data'] as List;
          } else if (ord is List) {
            rawList = ord;
          }
        } else if (d is List) {
          rawList = d;
        }

        final List<HomeOrder> loadedOrders = [];
        for (final item in rawList) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            final orderData = OrderData.fromJson(map);
            loadedOrders.add(HomeOrder.fromOrderData(orderData));
          }
        }

        final targetStatus = switch (status) {
          1 => HomeOrderStatus.newOrder,
          2 => HomeOrderStatus.accepted,
          3 => HomeOrderStatus.preparing,
          4 => HomeOrderStatus.ready,
          9 => HomeOrderStatus.delivered,
          10 => HomeOrderStatus.cancelled,
          _ => HomeOrderStatus.newOrder,
        };

        orders.removeWhere((o) => o.status == targetStatus);
        orders.insertAll(0, loadedOrders);
      }
    } catch (e) {
      debugPrint(
        '==================== GET WATER ORDERS ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '================================================================',
      );
    } finally {
      update();
    }
  }

  Future<void> fetchWaterSubscriptions({
    int limit = 10,
    int page = 1,
    String status = 'new',
  }) async {
    try {
      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      final queryParams = <String, dynamic>{
        'limit': limit,
        'page': page,
        'status': status,
      };

      debugPrint(
        '==================== GET WATER SUBSCRIPTIONS ====================',
      );
      debugPrint('Endpoint: ${ApiEndPoints.getwaterSubscriptions}');
      debugPrint('Query: $queryParams');

      final response = await DioClient().get(
        ApiEndPoints.getwaterSubscriptions,
        query: queryParams,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint(
        '================================================================',
      );

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true')) {
        List rawList = [];
        final d = dataMap['data'];
        if (d is Map) {
          final subs = d['subscriptions'];
          if (subs is Map && subs['data'] is List) {
            rawList = subs['data'] as List;
          } else if (subs is List) {
            rawList = subs;
          }
        } else if (d is List) {
          rawList = d;
        }

        final List<SubscriptionOrder> loadedSubscriptions = [];
        for (final item in rawList) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            // Online purchases stay `pending_payment` until paid (§6.14).
            if (map['status']?.toString() == 'pending_payment') continue;
            loadedSubscriptions.add(SubscriptionOrder.fromJson(map));
          }
        }

        final targetStatus = switch (status.toLowerCase()) {
          'new' => SubscriptionOrderStatus.newOrder,
          'active' => SubscriptionOrderStatus.active,
          'paused' => SubscriptionOrderStatus.paused,
          'cancelled' => SubscriptionOrderStatus.cancelled,
          _ => SubscriptionOrderStatus.newOrder,
        };

        subscriptionOrders.removeWhere((s) => s.status == targetStatus);
        subscriptionOrders.insertAll(0, loadedSubscriptions);
      }
    } catch (e) {
      debugPrint(
        '==================== GET WATER SUBSCRIPTIONS ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '======================================================================',
      );
    } finally {
      update();
    }
  }

  Future<void> acceptWaterSubscription(
    dynamic subscriptionId, {
    BuildContext? context,
  }) async {
    bool dialogShown = false;
    try {
      if (context != null && context.mounted) {
        showLoadingDialog(context);
        dialogShown = true;
      }

      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      dynamic id = subscriptionId;
      if (id is String) {
        final clean = id.replaceAll('#', '').trim();
        id = int.tryParse(clean) ?? clean;
      }

      final bodyMap = <String, dynamic>{'subscription_id': id};

      debugPrint(
        '==================== ACCEPT WATER SUBSCRIPTION ====================',
      );
      debugPrint('Endpoint: ${ApiEndPoints.acceptWaterSubscription}');
      debugPrint('Body: $bodyMap');

      final response = await DioClient().post(
        ApiEndPoints.acceptWaterSubscription,
        body: bodyMap,
        query: bodyMap,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint(
        '==================================================================',
      );

      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true' ||
              dataMap['status'] == 1 ||
              dataMap['status'] == '1')) {
        final message =
            S.current.waterSubscriptionAcceptedSuccessfully;
        if (context != null && context.mounted) {
          showToast(context, message);
        }

        // Optimistically remove from current list
        subscriptionOrders.removeWhere(
          (s) =>
              (s.rawId != null && s.rawId.toString() == id.toString()) ||
              s.orderId.replaceAll('#', '').trim() == id.toString(),
        );
        update();

        // Refresh subscriptions and home data
        await fetchWaterSubscriptions(limit: 10, page: 1, status: 'new');
        await fetchWaterSubscriptions(limit: 10, page: 1, status: 'active');
        await fetchHome();
      } else {
        final message =
            WaterApi.localMessage(dataMap) ?? S.current.waterFailedToAcceptSubscription;
        if (context != null && context.mounted) {
          showToast(context, message);
        }
      }
    } catch (e) {
      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }
      debugPrint(
        '==================== ACCEPT WATER SUBSCRIPTION ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '========================================================================',
      );
      if (context != null && context.mounted) {
        showToast(context, S.current.waterErrorAcceptingSubscription(friendlyError(e)));
      }
    } finally {
      update();
    }
  }

  Future<void> rejectWaterSubscription(
    dynamic subscriptionId, {
    String? reason,
    BuildContext? context,
  }) async {
    bool dialogShown = false;
    try {
      if (context != null && context.mounted) {
        showLoadingDialog(context);
        dialogShown = true;
      }

      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      dynamic id = subscriptionId;
      if (id is String) {
        final clean = id.replaceAll('#', '').trim();
        id = int.tryParse(clean) ?? clean;
      }

      final bodyMap = <String, dynamic>{'subscription_id': id};
      if (reason != null && reason.toString().trim().isNotEmpty) {
        bodyMap['reason'] = reason.toString().trim();
      }

      debugPrint(
        '==================== REJECT WATER SUBSCRIPTION ====================',
      );
      debugPrint('Endpoint: ${ApiEndPoints.rejectWaterSubscription}');
      debugPrint('Body: $bodyMap');

      final response = await DioClient().post(
        ApiEndPoints.rejectWaterSubscription,
        body: bodyMap,
        query: bodyMap,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint(
        '==================================================================',
      );

      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true' ||
              dataMap['status'] == 1 ||
              dataMap['status'] == '1')) {
        final message =
            S.current.waterSubscriptionRejectedSuccessfully;
        if (context != null && context.mounted) {
          showToast(context, message);
        }

        // Optimistically remove from current list
        subscriptionOrders.removeWhere(
          (s) =>
              (s.rawId != null && s.rawId.toString() == id.toString()) ||
              s.orderId.replaceAll('#', '').trim() == id.toString(),
        );
        update();

        // Refresh subscriptions and home data
        await fetchWaterSubscriptions(limit: 10, page: 1, status: 'new');
        await fetchWaterSubscriptions(limit: 10, page: 1, status: 'cancelled');
        await fetchHome();
      } else {
        final message =
            WaterApi.localMessage(dataMap) ?? S.current.waterFailedToRejectSubscription;
        if (context != null && context.mounted) {
          showToast(context, message);
        }
      }
    } catch (e) {
      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }
      debugPrint(
        '==================== REJECT WATER SUBSCRIPTION ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '========================================================================',
      );
      if (context != null && context.mounted) {
        showToast(context, S.current.waterErrorRejectingSubscription(friendlyError(e)));
      }
    } finally {
      update();
    }
  }

  Future<void> pauseWaterSubscription(
    dynamic subscriptionId, {
    String? reason,
    BuildContext? context,
  }) async {
    bool dialogShown = false;
    try {
      if (context != null && context.mounted) {
        showLoadingDialog(context);
        dialogShown = true;
      }

      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      dynamic id = subscriptionId;
      if (id is String) {
        final clean = id.replaceAll('#', '').trim();
        id = int.tryParse(clean) ?? clean;
      }

      final bodyMap = <String, dynamic>{'subscription_id': id};
      if (reason != null && reason.toString().trim().isNotEmpty) {
        bodyMap['reason'] = reason.toString().trim();
      }

      debugPrint(
        '==================== PAUSE WATER SUBSCRIPTION ====================',
      );
      debugPrint('Endpoint: ${ApiEndPoints.pauseWaterSubscription}');
      debugPrint('Body: $bodyMap');

      final response = await DioClient().post(
        ApiEndPoints.pauseWaterSubscription,
        body: bodyMap,
        query: bodyMap,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint(
        '==================================================================',
      );

      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true' ||
              dataMap['status'] == 1 ||
              dataMap['status'] == '1')) {
        final message =
            S.current.waterSubscriptionPausedSuccessfully;
        if (context != null && context.mounted) {
          showToast(context, message);
        }

        // Optimistically remove from current list
        subscriptionOrders.removeWhere(
          (s) =>
              (s.rawId != null && s.rawId.toString() == id.toString()) ||
              s.orderId.replaceAll('#', '').trim() == id.toString(),
        );
        update();

        // Refresh subscriptions and home data
        await fetchWaterSubscriptions(limit: 10, page: 1, status: 'active');
        await fetchWaterSubscriptions(limit: 10, page: 1, status: 'paused');
        await fetchHome();
      } else {
        final message =
            WaterApi.localMessage(dataMap) ?? S.current.waterFailedToPauseSubscription;
        if (context != null && context.mounted) {
          showToast(context, message);
        }
      }
    } catch (e) {
      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }
      debugPrint(
        '==================== PAUSE WATER SUBSCRIPTION ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '========================================================================',
      );
      if (context != null && context.mounted) {
        showToast(context, S.current.waterErrorPausingSubscription(friendlyError(e)));
      }
    } finally {
      update();
    }
  }

  Future<void> resumeWaterSubscription(
    dynamic subscriptionId, {
    BuildContext? context,
  }) async {
    bool dialogShown = false;
    try {
      if (context != null && context.mounted) {
        showLoadingDialog(context);
        dialogShown = true;
      }

      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      dynamic id = subscriptionId;
      if (id is String) {
        final clean = id.replaceAll('#', '').trim();
        id = int.tryParse(clean) ?? clean;
      }

      final bodyMap = <String, dynamic>{'subscription_id': id};

      debugPrint(
        '==================== RESUME WATER SUBSCRIPTION ====================',
      );
      debugPrint('Endpoint: ${ApiEndPoints.resumeWaterSubscription}');
      debugPrint('Body: $bodyMap');

      final response = await DioClient().post(
        ApiEndPoints.resumeWaterSubscription,
        body: bodyMap,
        query: bodyMap,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint(
        '==================================================================',
      );

      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true' ||
              dataMap['status'] == 1 ||
              dataMap['status'] == '1')) {
        final message =
            S.current.waterSubscriptionResumedSuccessfully;
        if (context != null && context.mounted) {
          showToast(context, message);
        }

        // Optimistically remove from current list
        subscriptionOrders.removeWhere(
          (s) =>
              (s.rawId != null && s.rawId.toString() == id.toString()) ||
              s.orderId.replaceAll('#', '').trim() == id.toString(),
        );
        update();

        // Refresh subscriptions and home data
        await fetchWaterSubscriptions(limit: 10, page: 1, status: 'paused');
        await fetchWaterSubscriptions(limit: 10, page: 1, status: 'active');
        await fetchHome();
      } else {
        final message =
            WaterApi.localMessage(dataMap) ?? S.current.waterFailedToResumeSubscription;
        if (context != null && context.mounted) {
          showToast(context, message);
        }
      }
    } catch (e) {
      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }
      debugPrint(
        '==================== RESUME WATER SUBSCRIPTION ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '========================================================================',
      );
      if (context != null && context.mounted) {
        showToast(context, S.current.waterErrorResumingSubscription(friendlyError(e)));
      }
    } finally {
      update();
    }
  }

  Future<void> acceptWaterOrder(
    dynamic orderId, {
    BuildContext? context,
  }) async {
    bool dialogShown = false;
    try {
      if (context != null && context.mounted) {
        showLoadingDialog(context);
        dialogShown = true;
      }

      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      dynamic id = orderId;
      if (id is String) {
        final clean = id.replaceAll('#', '').trim();
        id = int.tryParse(clean) ?? clean;
      }

      final queryParams = <String, dynamic>{'order_id': id};

      debugPrint(
        '==================== ACCEPT WATER ORDER ====================',
      );
      debugPrint('Endpoint: ${ApiEndPoints.AcceptWaterOrder}');
      debugPrint('Query: $queryParams');

      final response = await DioClient().get(
        ApiEndPoints.AcceptWaterOrder,
        query: queryParams,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint('===========================================================');

      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true' ||
              dataMap['status'] == 1 ||
              dataMap['status'] == '1')) {
        final message =
            S.current.orderAcceptedSuccessfully;
        if (context != null && context.mounted) {
          showToast(context, message);
        }

        // Optimistically remove from current list
        orders.removeWhere(
          (o) =>
              (o.rawId != null && o.rawId.toString() == id.toString()) ||
              o.orderId.replaceAll('#', '').trim() == id.toString(),
        );
        update();

        // Refresh orders and home data
        await fetchWaterOrders(limit: 10, status: 1);
        await fetchWaterOrders(limit: 10, status: 2);
        await fetchHome();
      } else {
        final message =
            WaterApi.localMessage(dataMap) ?? S.current.waterFailedToAcceptOrder;
        if (context != null && context.mounted) {
          showToast(context, message);
        }
      }
    } catch (e) {
      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }
      debugPrint(
        '==================== ACCEPT WATER ORDER ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '================================================================',
      );
      if (context != null && context.mounted) {
        showToast(context, S.current.waterErrorAcceptingOrder(friendlyError(e)));
      }
    } finally {
      update();
    }
  }

  Future<void> prepareWaterOrder(
    dynamic orderId, {
    BuildContext? context,
  }) async {
    bool dialogShown = false;
    try {
      if (context != null && context.mounted) {
        showLoadingDialog(context);
        dialogShown = true;
      }

      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      dynamic id = orderId;
      if (id is String) {
        final clean = id.replaceAll('#', '').trim();
        id = int.tryParse(clean) ?? clean;
      }

      final queryParams = <String, dynamic>{'order_id': id};

      debugPrint(
        '==================== PREPARE WATER ORDER ====================',
      );
      debugPrint('Endpoint: ${ApiEndPoints.PrepareWaterOrder}');
      debugPrint('Query: $queryParams');

      final response = await DioClient().get(
        ApiEndPoints.PrepareWaterOrder,
        query: queryParams,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint(
        '============================================================',
      );

      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true' ||
              dataMap['status'] == 1 ||
              dataMap['status'] == '1')) {
        final message =
            S.current.waterOrderMovedToPreparing;
        if (context != null && context.mounted) {
          showToast(context, message);
        }

        // Optimistically remove from current list
        orders.removeWhere(
          (o) =>
              (o.rawId != null && o.rawId.toString() == id.toString()) ||
              o.orderId.replaceAll('#', '').trim() == id.toString(),
        );
        update();

        // Refresh orders and home data
        await fetchWaterOrders(limit: 10, status: 2);
        await fetchWaterOrders(limit: 10, status: 3);
        await fetchHome();
      } else {
        final message =
            WaterApi.localMessage(dataMap) ?? S.current.waterFailedToPrepareOrder;
        if (context != null && context.mounted) {
          showToast(context, message);
        }
      }
    } catch (e) {
      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }
      debugPrint(
        '==================== PREPARE WATER ORDER ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '==================================================================',
      );
      if (context != null && context.mounted) {
        showToast(context, S.current.waterErrorPreparingOrder(friendlyError(e)));
      }
    } finally {
      update();
    }
  }

  Future<void> markAsReadyWaterOrder(
    dynamic orderId, {
    BuildContext? context,
  }) async {
    bool dialogShown = false;
    try {
      if (context != null && context.mounted) {
        showLoadingDialog(context);
        dialogShown = true;
      }

      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      dynamic id = orderId;
      if (id is String) {
        final clean = id.replaceAll('#', '').trim();
        id = int.tryParse(clean) ?? clean;
      }

      final queryParams = <String, dynamic>{'order_id': id};

      debugPrint(
        '==================== MARK AS READY WATER ORDER ====================',
      );
      debugPrint('Endpoint: ${ApiEndPoints.MarkAsReadyWaterOrder}');
      debugPrint('Query: $queryParams');

      final response = await DioClient().get(
        ApiEndPoints.MarkAsReadyWaterOrder,
        query: queryParams,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint(
        '============================================================',
      );

      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true' ||
              dataMap['status'] == 1 ||
              dataMap['status'] == '1')) {
        final message =
            S.current.waterOrderMarkedAsReady;
        if (context != null && context.mounted) {
          showToast(context, message);
        }

        // Optimistically remove from current list
        orders.removeWhere(
          (o) =>
              (o.rawId != null && o.rawId.toString() == id.toString()) ||
              o.orderId.replaceAll('#', '').trim() == id.toString(),
        );
        update();

        // Refresh orders and home data
        await fetchWaterOrders(limit: 10, status: 3);
        await fetchWaterOrders(limit: 10, status: 4);
        await fetchHome();
      } else {
        final message =
            WaterApi.localMessage(dataMap) ?? S.current.waterFailedToMarkOrderAsReady;
        if (context != null && context.mounted) {
          showToast(context, message);
        }
      }
    } catch (e) {
      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }
      debugPrint(
        '==================== MARK AS READY WATER ORDER ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '========================================================================',
      );
      if (context != null && context.mounted) {
        showToast(context, S.current.waterErrorMarkingOrderAsReady(friendlyError(e)));
      }
    } finally {
      update();
    }
  }

  /// Ready self-pickup order → handed over to the customer (status 9).
  /// `POST markSelfPickupCompleted {order_id}`: the server accepts a
  /// self-pickup order in Preparing or Ready only. Returns true on success.
  Future<bool> markWaterSelfPickupCompleted(
    dynamic orderId, {
    BuildContext? context,
  }) async {
    dynamic id = orderId;
    if (id is String) {
      final clean = id.replaceAll('#', '').trim();
      id = int.tryParse(clean) ?? clean;
    }
    bool dialogShown = false;
    void closeDialog() {
      if (!dialogShown) return;
      dialogShown = false;
      if (context != null && context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      } else {
        Get.back();
      }
    }

    try {
      if (context != null && context.mounted) {
        showLoadingDialog(context);
        dialogShown = true;
      }
      await WaterApi.prepare();
      final response = await DioClient().post(
        ApiEndPoints.markSelfPickupCompleted,
        body: {'order_id': id},
      );
      closeDialog();
      final body = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
      if (WaterApi.isOk(body)) {
        if (context != null && context.mounted) {
          showToast(context, S.current.waterOrderPickedUp);
        }
        orders.removeWhere(
          (o) =>
              (o.rawId != null && o.rawId.toString() == id.toString()) ||
              o.orderId.replaceAll('#', '').trim() == id.toString(),
        );
        update();
        await fetchWaterOrders(limit: 10, status: 4);
        await fetchHome();
        return true;
      }
      if (context != null && context.mounted) {
        showToast(
          context,
          WaterApi.message(body) ?? S.current.waterFailedToMarkPickedUp,
        );
      }
      return false;
    } catch (e) {
      closeDialog();
      debugPrint('markWaterSelfPickupCompleted error: $e');
      if (context != null && context.mounted) {
        showToast(context, S.current.waterFailedToMarkPickedUp);
      }
      return false;
    } finally {
      update();
    }
  }

  Future<void> cancelWaterOrder(
    dynamic orderId, {
    String? reason,
    BuildContext? context,
  }) async {
    bool dialogShown = false;
    try {
      if (context != null && context.mounted) {
        showLoadingDialog(context);
        dialogShown = true;
      }

      final token = await getSavedObject('token');
      if (token != null &&
          token.toString().isNotEmpty &&
          token.toString() != 'null') {
        DioClient().updateToken(token.toString());
      }

      dynamic id = orderId;
      if (id is String) {
        final clean = id.replaceAll('#', '').trim();
        id = int.tryParse(clean) ?? clean;
      }

      // W-04: the reason must reach the server (cancelWaterOrder `reason`,
      // kept in the order timeline and shown to the customer as
      // cancel_reason); it was only printed to the log.
      final queryParams = <String, dynamic>{
        'order_id': id,
        if (reason != null && reason.trim().isNotEmpty)
          'reason': reason.trim(),
      };

      debugPrint(
        '==================== CANCEL WATER ORDER ====================',
      );
      debugPrint('Endpoint: ${ApiEndPoints.CancelWaterOrder}');
      debugPrint('Query: $queryParams');

      final response = await DioClient().get(
        ApiEndPoints.CancelWaterOrder,
        query: queryParams,
      );

      debugPrint('Response Status Code: ${response.statusCode}');
      debugPrint('Response Data: ${response.data}');
      debugPrint('===========================================================');

      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }

      Map<String, dynamic>? dataMap;
      if (response.data is Map<String, dynamic>) {
        dataMap = response.data as Map<String, dynamic>;
      } else if (response.data is Map) {
        dataMap = Map<String, dynamic>.from(response.data as Map);
      } else if (response.data is String) {
        try {
          final decoded = jsonDecode(response.data as String);
          if (decoded is Map) {
            dataMap = Map<String, dynamic>.from(decoded);
          }
        } catch (_) {}
      }

      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true' ||
              dataMap['status'] == 1 ||
              dataMap['status'] == '1')) {
        final message =
            S.current.orderRejectedSuccessfully;
        if (context != null && context.mounted) {
          showToast(context, message);
        }

        // Optimistically remove from current list
        orders.removeWhere(
          (o) =>
              (o.rawId != null && o.rawId.toString() == id.toString()) ||
              o.orderId.replaceAll('#', '').trim() == id.toString(),
        );
        update();

        // Refresh orders and home data
        await fetchWaterOrders(limit: 10, status: 1);
        await fetchWaterOrders(limit: 10, status: 10);
        await fetchHome();
      } else {
        final message =
            WaterApi.localMessage(dataMap) ?? S.current.waterFailedToCancelOrder;
        if (context != null && context.mounted) {
          showToast(context, message);
        }
      }
    } catch (e) {
      if (dialogShown) {
        if (context != null && context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        } else {
          Get.back();
        }
        dialogShown = false;
      }
      debugPrint(
        '==================== CANCEL WATER ORDER ERROR ====================',
      );
      debugPrint('Error: $e');
      debugPrint(
        '================================================================',
      );
      if (context != null && context.mounted) {
        showToast(context, S.current.waterErrorCancellingOrder(friendlyError(e)));
      }
    } finally {
      update();
    }
  }

  bool get isSubscriptionTab => selectedTabIndex == 1;

  List<String> get activeFilters =>
      isSubscriptionTab ? subscriptionFilters : filters;

  List<HomeOrder> get filteredOrders {
    final index = selectedFilterIndex.clamp(0, filters.length - 1);
    final status = switch (index) {
      0 => HomeOrderStatus.newOrder,
      1 => HomeOrderStatus.accepted,
      2 => HomeOrderStatus.preparing,
      3 => HomeOrderStatus.ready,
      4 => HomeOrderStatus.delivered,
      5 => HomeOrderStatus.cancelled,
      _ => HomeOrderStatus.newOrder,
    };
    var list = orders.where((o) => o.status == status).toList();
    final query = searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list
          .where(
            (o) =>
                o.customerName.toLowerCase().contains(query) ||
                o.orderId.toLowerCase().contains(query) ||
                o.itemLabel.toLowerCase().contains(query),
          )
          .toList();
    }
    return list;
  }

  List<SubscriptionOrder> get filteredSubscriptionOrders {
    final index = selectedFilterIndex.clamp(0, subscriptionFilters.length - 1);
    final status = switch (index) {
      0 => SubscriptionOrderStatus.newOrder,
      1 => SubscriptionOrderStatus.active,
      2 => SubscriptionOrderStatus.paused,
      3 => SubscriptionOrderStatus.cancelled,
      _ => SubscriptionOrderStatus.newOrder,
    };
    var list = subscriptionOrders.where((o) => o.status == status).toList();
    final query = searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list
          .where(
            (o) =>
                o.customerName.toLowerCase().contains(query) ||
                o.orderId.toLowerCase().contains(query) ||
                o.productLabel.toLowerCase().contains(query),
          )
          .toList();
    }
    return list;
  }

  void selectOrderType(int index) {
    if (WaterApi.isGas) index = 0; // gas has no subscriptions
    selectedTabIndex = index;
    selectedFilterIndex = 0;
    if (index == 0) {
      fetchWaterOrders(limit: 10, status: 1);
    } else if (index == 1) {
      fetchWaterSubscriptions(limit: 10, page: 1, status: 'new');
    }
    update();
  }

  void onBottomNavSelect(int index) {
    fetchUnreadChatCount();
    if (index == bottomNavIndex) {
      if (index == 2) {
        final chatController = Get.isRegistered<ChatController>()
            ? Get.find<ChatController>()
            : Get.put(ChatController(), permanent: true);
        final ctx = Get.context;
        if (ctx != null) {
          chatController.getAllConversations(ctx);
        }
      } else if (index == 4) {
        if (Get.isRegistered<WaterAccountController>()) {
          Get.find<WaterAccountController>().fetchProfile();
        }
      }
      return;
    }
    bottomNavIndex = index;
    if (index == 2) {
      final chatController = Get.isRegistered<ChatController>()
          ? Get.find<ChatController>()
          : Get.put(ChatController(), permanent: true);
      final ctx = Get.context;
      if (ctx != null) {
        chatController.getAllConversations(ctx);
      }
    } else if (index == 4) {
      if (Get.isRegistered<WaterAccountController>()) {
        Get.find<WaterAccountController>().fetchProfile();
      }
    } else if (index == 0 || index == 1) {
      if (selectedTabIndex == 0) {
        if (selectedFilterIndex == 0) {
          fetchWaterOrders(limit: 10, status: 1);
        } else if (selectedFilterIndex == 1) {
          fetchWaterOrders(limit: 10, status: 2);
        } else if (selectedFilterIndex == 2) {
          fetchWaterOrders(limit: 10, status: 3);
        } else if (selectedFilterIndex == 3) {
          fetchWaterOrders(limit: 10, status: 4);
        } else if (selectedFilterIndex == 4) {
          fetchWaterOrders(limit: 10, status: 9);
        } else if (selectedFilterIndex == 5) {
          fetchWaterOrders(limit: 10, status: 10);
        }
      } else if (selectedTabIndex == 1) {
        if (selectedFilterIndex == 0) {
          fetchWaterSubscriptions(limit: 10, page: 1, status: 'new');
        } else if (selectedFilterIndex == 1) {
          fetchWaterSubscriptions(limit: 10, page: 1, status: 'active');
        } else if (selectedFilterIndex == 2) {
          fetchWaterSubscriptions(limit: 10, page: 1, status: 'paused');
        } else if (selectedFilterIndex == 3) {
          fetchWaterSubscriptions(limit: 10, page: 1, status: 'cancelled');
        }
      }
    }
    update();
  }

  void selectFilter(int index) {
    selectedFilterIndex = index;
    if (selectedTabIndex == 0) {
      if (index == 0) {
        fetchWaterOrders(limit: 10, status: 1);
      } else if (index == 1) {
        fetchWaterOrders(limit: 10, status: 2);
      } else if (index == 2) {
        fetchWaterOrders(limit: 10, status: 3);
      } else if (index == 3) {
        fetchWaterOrders(limit: 10, status: 4);
      } else if (index == 4) {
        fetchWaterOrders(limit: 10, status: 9);
      } else if (index == 5) {
        fetchWaterOrders(limit: 10, status: 10);
      }
    } else if (selectedTabIndex == 1) {
      if (index == 0) {
        fetchWaterSubscriptions(limit: 10, page: 1, status: 'new');
      } else if (index == 1) {
        fetchWaterSubscriptions(limit: 10, page: 1, status: 'active');
      } else if (index == 2) {
        fetchWaterSubscriptions(limit: 10, page: 1, status: 'paused');
      } else if (index == 3) {
        fetchWaterSubscriptions(limit: 10, page: 1, status: 'cancelled');
      }
    }
    update();
  }

  void toggleStore(bool value) {
    isStoreOpen = value;
    update();
  }

  Future<void> fetchUnreadChatCount() async {
    try {
      final token = await getSavedObject("token");
      if (token == null ||
          token.toString().isEmpty ||
          token.toString() == "null") {
        return;
      }
      DioClient().updateToken(token.toString());
      final response = await DioClient().get(
        ApiEndPoints.totalUnreadMessagesCount,
      );
      if (response.data != null && response.data['status'] == true) {
        final count = response.data['data']?['total_unread_messages_count'];
        unreadChatCount = (count is int)
            ? count
            : int.tryParse(count?.toString() ?? '0') ?? 0;
        update();
      }
    } catch (e) {
      debugPrint("fetchUnreadChatCount error: $e");
    }
  }

  @override
  void onClose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.onClose();
  }
}
