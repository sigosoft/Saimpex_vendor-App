import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart' hide FormData;
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/controller/preorders_controller.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/model/home_model.dart';
import 'package:saimpex_vendor/pharmacy/model/pharmacy_pending_orders_model.dart';
import 'package:saimpex_vendor/pharmacy/model/pharmacy_prescriptions_model.dart';
import 'package:saimpex_vendor/utils/localization_service.dart';
import 'package:saimpex_vendor/utils/utils.dart';
import 'package:saimpex_vendor/utils/vendor_app_router.dart';

class PharmacyHomeController extends GetxController {
  bool isStoreOpen = true;
  int selectedOrderType = 0;
  int selectedFilterIndex = 0;
  int bottomNavIndex = 0;
  int unreadChatCount = 0;
  final searchController = TextEditingController();

  HomeModel? homeData;
  bool isLoadingHome = false;
  List<OrderData> ordersList = [];
  Map<String, dynamic>? rawSummary;
  Map<String, dynamic>? rawVendor;
  Map<String, dynamic>? rawScreen;
  Map<String, dynamic>? rawPharmacy;
  Map<String, dynamic>? rawKpis;
  Map<String, dynamic>? rawAtAGlance;

  String? cachedShopName;

  Future<void> loadCachedShopName() async {
    final name = (await getSavedObject("name"))?.toString().trim() ??
        (await getSavedObject("storeName"))?.toString().trim() ??
        (await getSavedObject("vendorName"))?.toString().trim() ??
        (await getSavedObject("pharmacyName"))?.toString().trim();
    if (name != null && name.isNotEmpty && name != 'null') {
      cachedShopName = name;
      update();
    }
  }

  void setShopName(String? name) {
    if (name != null && name.trim().isNotEmpty && name.trim() != 'null') {
      cachedShopName = name.trim();
      savename("name", cachedShopName!);
      update();
    }
  }

  String get shopName {
    // 1. Check rawVendor
    final rawName = rawVendor?['name']?.toString().trim() ??
        rawVendor?['pharmacy_name']?.toString().trim() ??
        rawVendor?['shop_name']?.toString().trim() ??
        rawVendor?['store_name']?.toString().trim();
    if (rawName != null && rawName.isNotEmpty && rawName != 'null') {
      return rawName;
    }

    // 2. Check vendor in homeData with locale matching
    final vendor = homeData?.data?.vendor;
    if (vendor != null) {
      final lang = LocalizationService.currentLanguageCode;
      if (lang == 'fr' && vendor.nameFr != null && vendor.nameFr!.trim().isNotEmpty) {
        return vendor.nameFr!.trim();
      } else if (lang == 'ar' && vendor.nameAr != null && vendor.nameAr!.trim().isNotEmpty) {
        return vendor.nameAr!.trim();
      } else if (vendor.nameEn != null && vendor.nameEn!.trim().isNotEmpty) {
        return vendor.nameEn!.trim();
      }
      final fallback = vendor.nameEn ?? vendor.nameFr ?? vendor.nameAr;
      if (fallback != null && fallback.trim().isNotEmpty && fallback != 'null') {
        return fallback.trim();
      }
    }

    // 3. Check rawPharmacy
    final pharmacyName = rawPharmacy?['name']?.toString().trim() ??
        rawPharmacy?['pharmacy_name']?.toString().trim() ??
        rawPharmacy?['shop_name']?.toString().trim();
    if (pharmacyName != null && pharmacyName.isNotEmpty && pharmacyName != 'null') {
      return pharmacyName;
    }

    // 4. Check rawScreen welcome map
    final welcome = rawScreen?['welcome'];
    if (welcome is Map) {
      final welcomeName = welcome['name']?.toString().trim() ??
          welcome['shop_name']?.toString().trim() ??
          welcome['pharmacy_name']?.toString().trim() ??
          welcome['store_name']?.toString().trim();
      if (welcomeName != null && welcomeName.isNotEmpty && welcomeName != 'null') {
        return welcomeName;
      }
    }

    // 5. Check cached name from local storage
    if (cachedShopName != null && cachedShopName!.isNotEmpty && cachedShopName != 'null') {
      return cachedShopName!;
    }

    return '';
  }

  bool isLoadingPrescriptions = false;

  /// Set when the visible order list failed to load (shown with Retry
  /// instead of "No orders found"); cleared when a list load starts.
  String? ordersLoadError;
  List<PrescriptionItem> prescriptionsList = [];
  bool isLoadingUnderReviewPrescriptions = false;
  List<PrescriptionItem> underReviewPrescriptionsList = [];
  bool isLoadingReviewedPrescriptions = false;
  List<PrescriptionItem> reviewedPrescriptionsList = [];
  bool isLoadingQuotedPrescriptions = false;
  List<PrescriptionItem> quotedPrescriptionsList = [];
  bool isReviewingPrescription = false;
  int? reviewingPrescriptionId;
  bool isMarkingPrescriptionReviewed = false;
  int? markingPrescriptionReviewedId;
  bool isRejectingPrescription = false;
  int? rejectingPrescriptionId;
  bool isSubmittingQuote = false;
  int? submittingQuotePrescriptionId;
  bool isLoadingPrescriptionToPrepareOrders = false;
  List<PharmacyPendingOrderItem> prescriptionToPrepareOrdersList = [];
  PharmacyPendingOrdersModel? prescriptionToPrepareOrdersData;
  bool isLoadingPrescriptionPreparingOrders = false;
  List<PharmacyPendingOrderItem> prescriptionPreparingOrdersList = [];
  PharmacyPendingOrdersModel? prescriptionPreparingOrdersData;
  bool isLoadingPrescriptionReadyOrders = false;
  List<PharmacyPendingOrderItem> prescriptionReadyOrdersList = [];
  PharmacyPendingOrdersModel? prescriptionReadyOrdersData;
  bool isLoadingPrescriptionDeliveredOrders = false;
  List<PharmacyPendingOrderItem> prescriptionDeliveredOrdersList = [];
  PharmacyPendingOrdersModel? prescriptionDeliveredOrdersData;

  bool isLoadingOtcOrders = false;
  List<PharmacyPendingOrderItem> otcOrdersList = [];
  PharmacyPendingOrdersModel? otcOrdersData;
  bool isAcceptingOrder = false;
  int? acceptingOrderId;
  bool isCancellingOrder = false;
  int? cancellingOrderId;

  bool isLoadingOtcAcceptedOrders = false;
  List<PharmacyPendingOrderItem> otcAcceptedOrdersList = [];
  PharmacyPendingOrdersModel? otcAcceptedOrdersData;
  bool isPreparingOrder = false;
  int? preparingOrderId;

  bool isLoadingOtcPreparingOrders = false;
  List<PharmacyPendingOrderItem> otcPreparingOrdersList = [];
  PharmacyPendingOrdersModel? otcPreparingOrdersData;
  bool isMarkingReadyOrder = false;
  int? markingReadyOrderId;

  bool isLoadingOtcReadyOrders = false;
  List<PharmacyPendingOrderItem> otcReadyOrdersList = [];
  PharmacyPendingOrdersModel? otcReadyOrdersData;

  bool isLoadingOtcDeliveredOrders = false;
  List<PharmacyPendingOrderItem> otcDeliveredOrdersList = [];
  PharmacyPendingOrdersModel? otcDeliveredOrdersData;

  bool isLoadingOtcCancelledOrders = false;
  List<PharmacyPendingOrderItem> otcCancelledOrdersList = [];
  PharmacyPendingOrdersModel? otcCancelledOrdersData;

  final prescriptionFilters = const [
    'New Orders',
    'Under Review',
    'Review Completed',
    'Awaiting Payment',
    'To Prepare',
    'Preparing',
    'Ready',
    'Delivered',
  ];

  final otcFilters = const [
    'New Orders',
    'Accepted',
    'Preparing',
    'Ready',
    'Delivered',
    'Cancelled',
  ];

  @override
  void onInit() {
    super.onInit();
    loadCachedShopName();
    fetchPharmacyPrescriptions();
    fetchPharmacyPrescriptions(status: 'under_review');
    fetchPharmacyPrescriptions(status: 'reviewed');
    fetchPharmacyPrescriptions(status: 'quoted');
    fetchPharmacyOrders(tab: 'prescription', status: 2);
    fetchPharmacyOrders(tab: 'prescription', status: 3);
    fetchPharmacyOrders(tab: 'prescription', status: 4);
    fetchPharmacyOrders(tab: 'prescription', status: 9);
    fetchPharmacyOrders(status: 1);
    fetchPharmacyOrders(status: 2);
    fetchPharmacyOrders(status: 3);
    fetchPharmacyOrders(status: 4);
    fetchPharmacyOrders(status: 9);
    fetchPharmacyOrders(status: 10);
    fetchPharmacyHome();
    fetchUnreadChatCount();
  }

  bool get isOtcTab => selectedOrderType == 1;

  List<String> get activeFilters => isOtcTab ? otcFilters : prescriptionFilters;

  int get currentOrderStatus {
    if (isOtcTab) {
      switch (selectedFilterIndex) {
        case 0:
          return 1; // New Orders
        case 1:
          return 2; // Accepted
        case 2:
          return 3; // Preparing
        case 3:
          return 4; // Ready
        case 4:
          return 9; // Delivered
        case 5:
          return 10; // Cancelled
        default:
          return 1;
      }
    } else {
      switch (selectedFilterIndex) {
        case 0:
          return 1; // New Orders
        case 1:
          return 2; // Under Review
        case 2:
          return 3; // Review Completed
        case 3:
          return 4; // Awaiting Payment
        // Paid prescription orders use the order statuses, as their lists
        // do (fetchPharmacyOrders tab: prescription, status 2/3/4/9). This
        // sent 5, 6, 7 and 8: `home` refuses 5–7 (422), which wiped the
        // dashboard to 0, and 8 means "on the way", not delivered.
        case 4:
          return 2; // To Prepare (accepted)
        case 5:
          return 3; // Preparing
        case 6:
          return 4; // Ready
        case 7:
          return 9; // Delivered
        default:
          return 1;
      }
    }
  }

  /// Server count for a prescription stage (`pharmacy.new_prescriptions`,
  /// `under_review`, `review_completed`, `awaiting_payment` on the home
  /// call): the same numbers as the Home cards.
  int? _serverStageCount(String key) {
    final v = rawPharmacy?[key];
    return v == null ? null : int.tryParse(v.toString());
  }

  /// Rows of an order chip: the server's paginated `total`, plus any rows
  /// added on top of that page (To Prepare also lists paid new orders).
  /// The list holds one page (limit 10), so its length undercounted.
  int _ordersCount(
    List<PharmacyPendingOrderItem> list,
    PharmacyPendingOrdersModel? data,
  ) {
    final total = int.tryParse('${data?.data?.total ?? ''}');
    if (total == null) return list.length;
    final pageRows = data?.data?.data?.length ?? 0;
    final extra = list.length - pageRows;
    return total + (extra > 0 ? extra : 0);
  }

  /// The count for one status chip of the current tab.
  int _chipCount(int index) {
    if (!isOtcTab) {
      switch (index) {
        case 0:
          return int.tryParse(newPrescriptionsCount) ??
              prescriptionsList.length;
        case 1:
          return _serverStageCount('under_review') ??
              underReviewPrescriptionsList.length;
        case 2:
          return _serverStageCount('review_completed') ??
              reviewedPrescriptionsList.length;
        case 3:
          return _serverStageCount('awaiting_payment') ??
              quotedPrescriptionsList.length;
        case 4:
          return _ordersCount(
            prescriptionToPrepareOrdersList,
            prescriptionToPrepareOrdersData,
          );
        case 5:
          return _ordersCount(
            prescriptionPreparingOrdersList,
            prescriptionPreparingOrdersData,
          );
        case 6:
          return _ordersCount(
            prescriptionReadyOrdersList,
            prescriptionReadyOrdersData,
          );
        case 7:
          return _ordersCount(
            prescriptionDeliveredOrdersList,
            prescriptionDeliveredOrdersData,
          );
      }
      return 0;
    }
    switch (index) {
      case 0:
        return _ordersCount(otcOrdersList, otcOrdersData);
      case 1:
        return _ordersCount(otcAcceptedOrdersList, otcAcceptedOrdersData);
      case 2:
        return _ordersCount(otcPreparingOrdersList, otcPreparingOrdersData);
      case 3:
        return _ordersCount(otcReadyOrdersList, otcReadyOrdersData);
      case 4:
        return _ordersCount(otcDeliveredOrdersList, otcDeliveredOrdersData);
      case 5:
        return _ordersCount(otcCancelledOrdersList, otcCancelledOrdersData);
    }
    return 0;
  }

  /// Badge on the selected status chip. Retest 6 Nov (VA-23): "New orders"
  /// showed 09 (every prescription on the page) while Home said "New
  /// prescriptions 1"; prescription stages now use the same server counts
  /// as Home, order stages the server's total.
  String get filterBadgeLabel {
    final n = _chipCount(selectedFilterIndex);
    if (n <= 0) return '';
    return n < 10 ? '0$n' : '$n';
  }

  /// Badges on the Prescription / OTC switch: the new items waiting in each
  /// (the Home "New prescriptions" / "New OTC orders" numbers). They copied
  /// the selected chip's list, so they jumped 9 → 1 → 0 between chips.
  String? get prescriptionBadge {
    final n = int.tryParse(newPrescriptionsCount) ?? 0;
    return n > 0 ? '$n' : null;
  }

  String? get otcBadge {
    final n = int.tryParse(newOtcCount) ?? 0;
    return n > 0 ? '$n' : null;
  }

  String get newPrescriptionsCount {
    final v =
        rawPharmacy?['new_prescriptions'] ??
        rawKpis?['new_prescriptions'] ??
        rawSummary?['new_prescriptions'] ??
        rawScreen?['new_prescriptions'];
    if (v != null) return v.toString();
    if (prescriptionsList.isNotEmpty) {
      return prescriptionsList.length.toString();
    }
    return '0';
  }

  String get newOtcCount {
    final v =
        rawPharmacy?['new_otc'] ??
        rawAtAGlance?['new_otc'] ??
        rawKpis?['new_otc'] ??
        rawSummary?['new_otc'] ??
        rawSummary?['new_otc_orders'];
    if (v != null) return v.toString();
    if (otcOrdersList.isNotEmpty) {
      return otcOrdersList.length.toString();
    }
    return '0';
  }

  String get preparingCount {
    final v =
        rawPharmacy?['preparing'] ??
        rawKpis?['preparing'] ??
        rawSummary?['preparing_orders_count'] ??
        rawSummary?['preparing_orders'] ??
        rawSummary?['preparing'];
    if (v != null) return v.toString();
    if (otcPreparingOrdersList.isNotEmpty) {
      return otcPreparingOrdersList.length.toString();
    }
    return '0';
  }

  String get readyCount {
    final v =
        rawPharmacy?['ready'] ??
        rawKpis?['ready'] ??
        rawSummary?['ready_orders_count'] ??
        rawSummary?['ready_orders'] ??
        rawSummary?['ready'];
    if (v != null) return v.toString();
    if (otcReadyOrdersList.isNotEmpty) {
      return otcReadyOrdersList.length.toString();
    }
    return '0';
  }

  String get totalOrdersValue {
    final v =
        rawSummary?['total_orders'] ??
        homeData?.data?.summary?.totalOrders ??
        rawKpis?['orders'] ??
        rawAtAGlance?['orders'] ??
        rawSummary?['orders'];
    if (v != null) return v.toString();
    return ordersList.length.toString();
  }

  String get completedOrdersValue {
    final v =
        rawSummary?['completed_orders_count'] ??
        homeData?.data?.summary?.completedOrdersCount ??
        rawKpis?['completed'] ??
        rawAtAGlance?['completed'] ??
        rawSummary?['completed_orders'] ??
        rawSummary?['completed'];
    if (v != null) return v.toString();
    if (otcDeliveredOrdersList.isNotEmpty) {
      return otcDeliveredOrdersList.length.toString();
    }
    return '0';
  }

  String get revenueValue {
    final v =
        rawSummary?['revenue'] ??
        rawKpis?['revenue'] ??
        rawAtAGlance?['revenue'] ??
        rawPharmacy?['revenue'] ??
        rawScreen?['revenue'] ??
        rawSummary?['revenue_total'] ??
        rawSummary?['total_revenue'];
    if (v != null) return v.toString();
    return '0';
  }

  String _getPharmacyHomeUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.pharmacyHome.trim().replaceFirst(
      RegExp(r'^/'),
      '',
    );
    var url = '$base/$endpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  /// Counts loads the vendor asked for, so a quiet one can tell it is outdated.
  int _loads = 0;

  bool _isSuccess(dynamic body) =>
      body is Map && (body['status'] == true || '${body['status']}' == 'true');

  Future<void> fetchPharmacyHome({String? keyword, bool quiet = false}) async {
    final loads = quiet ? _loads : ++_loads;
    if (!quiet) {
    isLoadingHome = true;
    update();
    }
    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      } else {
        isLoadingHome = false;
        update();
        return;
      }

      // The delivery times of pre-orders, for the order cards' badge.
      final preorders = Get.isRegistered<PreordersController>()
          ? Get.find<PreordersController>()
          // permanent: a second Home, opened from a notification, must not
          // take it away from the badges already listening.
          : Get.put(PreordersController(), permanent: true);
      unawaited(preorders.fetch());

      final savedVendorType = await getSavedObject("vendorType");
      final savedAppType = await getSavedObject(VendorAppRouter.storageKey);
      final vendorType =
          (savedVendorType != null &&
              savedVendorType.toString().isNotEmpty &&
              savedVendorType.toString() != "0")
          ? savedVendorType.toString()
          : (savedAppType?.toString().isNotEmpty == true
                ? savedAppType.toString()
                : "3");

      final queryParams = <String, dynamic>{
        'vendor_type': vendorType,
        'order_status': currentOrderStatus,
        'limit': 10,
      };

      final searchKey = keyword ?? searchController.text.trim();
      if (searchKey.isNotEmpty) {
        queryParams['keyword'] = searchKey;
      }

      final url = _getPharmacyHomeUrl(queryParams);
      debugPrint("==================== GET PHARMACY HOME ====================");
      debugPrint("API Call: GET $url");
      debugPrint("Endpoint: ${ApiEndPoints.pharmacyHome}");
      debugPrint("Query: $queryParams");
      debugPrint("Request Body: null (GET request)");

      print("==================== GET PHARMACY HOME ====================");
      print("API Call: GET $url");
      print("Endpoint: ${ApiEndPoints.pharmacyHome}");
      print("Query: $queryParams");
      print("Request Body: null (GET request)");

      final response = await DioClient().get(
        ApiEndPoints.pharmacyHome,
        query: queryParams,
      );
      // A quiet reload never replaces a list with a refusal, or with an answer
      // older than what the vendor has loaded since.
      if (quiet && (loads != _loads || !_isSuccess(response.data))) return;

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint("==========================================================");

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print("==========================================================");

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
          final vendorMap = d['vendor'];
          if (vendorMap is Map) {
            rawVendor = Map<String, dynamic>.from(vendorMap);
          }
          final screenMap = d['screen'];
          if (screenMap is Map) {
            rawScreen = Map<String, dynamic>.from(screenMap);
            final pharmacyMap = rawScreen!['pharmacy'];
            if (pharmacyMap is Map) {
              rawPharmacy = Map<String, dynamic>.from(pharmacyMap);
            }
            final kpisMap = rawScreen!['kpis'];
            if (kpisMap is Map) {
              rawKpis = Map<String, dynamic>.from(kpisMap);
            }
            final glanceMap = rawScreen!['at_a_glance'];
            if (glanceMap is Map) {
              rawAtAGlance = Map<String, dynamic>.from(glanceMap);
            }
            final welcomeMap = rawScreen!['welcome'];
            if (welcomeMap is Map && welcomeMap['is_open'] is bool) {
              isStoreOpen = welcomeMap['is_open'] as bool;
            }
          }
        }
        ordersList = homeData?.data?.orders?.data ?? [];
        final resolvedName = shopName;
        if (resolvedName.isNotEmpty) {
          cachedShopName = resolvedName;
          savename("name", resolvedName);
        }
      }
      // A refused reload keeps the last good figures: wiping them showed
      // every dashboard number as 0 until the next successful load.
    } catch (e) {
      if (quiet) return;
      debugPrint(
        "==================== GET PHARMACY HOME ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "================================================================",
      );

      print(
        "==================== GET PHARMACY HOME ERROR ====================",
      );
      print("Error: $e");
      print("================================================================");
      // Keep the last good figures (see above).
    } finally {
      if (!quiet) {
      isLoadingHome = false;
      }
      update();
    }
  }

  String _getPharmacyPrescriptionsUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.pharmacyPrescriptions.trim().replaceFirst(
      RegExp(r'^/'),
      '',
    );
    final cleanEndpoint = endpoint.startsWith('vendorapp/')
        ? endpoint
        : 'vendorapp/$endpoint';
    var url = '$base/$cleanEndpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  Future<void> fetchPharmacyPrescriptions({
    String? status,
    String? keyword,
    bool quiet = false,
  }) async {
    final isUnderReview = status == 'under_review';
    final isReviewed = status == 'reviewed';
    final isQuoted = status == 'quoted';
    final loads = quiet ? _loads : ++_loads;
    if (!quiet) {
    if (isUnderReview) {
      isLoadingUnderReviewPrescriptions = true;
    } else if (isReviewed) {
      isLoadingReviewedPrescriptions = true;
    } else if (isQuoted) {
      isLoadingQuotedPrescriptions = true;
    } else {
      isLoadingPrescriptions = true;
    }
    ordersLoadError = null;
    update();
    }
    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      } else {
        if (isUnderReview) {
          isLoadingUnderReviewPrescriptions = false;
        } else if (isReviewed) {
          isLoadingReviewedPrescriptions = false;
        } else if (isQuoted) {
          isLoadingQuotedPrescriptions = false;
        } else {
          isLoadingPrescriptions = false;
        }
        update();
        return;
      }

      // No status = the New tab: only `uploaded` prescriptions. Without the
      // filter the server sent every prescription (accepted, quoted...), all
      // drawn as new, and Review failed on them (retest 4 Nov).
      final queryParams = <String, dynamic>{
        'limit': 10,
        'status': (status != null && status.isNotEmpty) ? status : 'uploaded',
      };

      final searchKey = keyword ?? searchController.text.trim();
      if (searchKey.isNotEmpty) {
        queryParams['keyword'] = searchKey;
      }

      final url = _getPharmacyPrescriptionsUrl(queryParams);
      debugPrint(
        "==================== GET PHARMACY PRESCRIPTIONS ====================",
      );
      debugPrint("API Call: GET $url");
      debugPrint("Endpoint: ${ApiEndPoints.pharmacyPrescriptions}");
      debugPrint("Query: $queryParams");
      debugPrint("Request Body: null (GET request)");

      print(
        "==================== GET PHARMACY PRESCRIPTIONS ====================",
      );
      print("API Call: GET $url");
      print("Endpoint: ${ApiEndPoints.pharmacyPrescriptions}");
      print("Query: $queryParams");
      print("Request Body: null (GET request)");

      final response = await DioClient().get(
        ApiEndPoints.pharmacyPrescriptions,
        query: queryParams,
      );
      // A quiet reload never replaces a list with a refusal, or with an answer
      // older than what the vendor has loaded since.
      if (quiet && (loads != _loads || !_isSuccess(response.data))) return;

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "===================================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print(
        "===================================================================",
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

      List<PrescriptionItem> loaded = [];
      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true')) {
        final d = dataMap['data'];
        if (d is Map) {
          final prescriptionsObj = d['prescriptions'];
          if (prescriptionsObj is Map && prescriptionsObj['data'] is List) {
            loaded = (prescriptionsObj['data'] as List)
                .map(
                  (e) => PrescriptionItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList();
          } else if (d['data'] is List) {
            loaded = (d['data'] as List)
                .map(
                  (e) => PrescriptionItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList();
          } else if (d['prescriptions'] is List) {
            loaded = (d['prescriptions'] as List)
                .map(
                  (e) => PrescriptionItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList();
          }
        } else if (dataMap['prescriptions'] is List) {
          loaded = (dataMap['prescriptions'] as List)
              .map(
                (e) => PrescriptionItem.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList();
        }
      }
      // Filter out rejected prescriptions so they do not show in pharmacy prescriptions lists and screens
      loaded = loaded.where((item) {
        final s = item.status?.trim().toLowerCase();
        return s != 'rejected' && s != 'reject';
      }).toList();

      ordersLoadError = null;
      if (isUnderReview) {
        underReviewPrescriptionsList = loaded;
      } else if (isReviewed) {
        reviewedPrescriptionsList = loaded;
      } else if (isQuoted) {
        quotedPrescriptionsList = loaded;
      } else {
        prescriptionsList = loaded
            .where((p) => (p.status ?? 'uploaded').trim().toLowerCase() == 'uploaded')
            .toList();
      }
    } catch (e) {
      if (quiet) return;
      debugPrint(
        "==================== GET PHARMACY PRESCRIPTIONS ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "=========================================================================",
      );

      ordersLoadError = friendlyError(e);
      print(
        "==================== GET PHARMACY PRESCRIPTIONS ERROR ====================",
      );
      print("Error: $e");
      print(
        "=========================================================================",
      );
      if (isUnderReview) {
        underReviewPrescriptionsList = [];
      } else if (isReviewed) {
        reviewedPrescriptionsList = [];
      } else if (isQuoted) {
        quotedPrescriptionsList = [];
      } else {
        prescriptionsList = [];
      }
    } finally {
      if (!quiet) {
      if (isUnderReview) {
        isLoadingUnderReviewPrescriptions = false;
      } else if (isReviewed) {
        isLoadingReviewedPrescriptions = false;
      } else if (isQuoted) {
        isLoadingQuotedPrescriptions = false;
      } else {
        isLoadingPrescriptions = false;
      }
      }
      update();
    }
  }

  String _getPharmacyOrdersUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.pharmacyOrders.trim().replaceFirst(
      RegExp(r'^/'),
      '',
    );
    final cleanEndpoint = endpoint.startsWith('vendorapp/')
        ? endpoint
        : 'vendorapp/$endpoint';
    var url = '$base/$cleanEndpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  /// One page of `pharmacyOrders`; empty on any failure.
  Future<List<PharmacyPendingOrderItem>> _fetchOrderItems(
    Map<String, dynamic> query,
  ) async {
    try {
      final response = await DioClient().get(
        ApiEndPoints.pharmacyOrders,
        query: query,
      );
      final body = response.data is String
          ? jsonDecode(response.data as String)
          : response.data;
      if (body is! Map || '${body['status']}' != 'true') return [];
      final d = body['data'];
      final rows = d is Map
          ? (d['orders'] is Map ? d['orders']['data'] : (d['data'] ?? d['orders']))
          : null;
      if (rows is! List) return [];
      return rows
          .whereType<Map>()
          .map((e) => PharmacyPendingOrderItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> fetchPharmacyOrders({
    int? status,
    String? keyword,
    String? tab,
    bool quiet = false,
  }) async {
    final effectiveTab = tab ?? (isOtcTab ? 'otc' : 'prescription');
    final isPrescription = effectiveTab == 'prescription';
    final orderStatus = status ??
        (isPrescription
            ? (selectedFilterIndex == 7
                ? 9
                : (selectedFilterIndex == 6
                    ? 4
                    : (selectedFilterIndex == 5 ? 3 : 2)))
            : (selectedFilterIndex == 5
                ? 10
                : (selectedFilterIndex == 4
                    ? 9
                    : (selectedFilterIndex == 3
                        ? 4
                        : (selectedFilterIndex == 2
                            ? 3
                            : (selectedFilterIndex == 1 ? 2 : 1))))));
    final loads = quiet ? _loads : ++_loads;
    if (!quiet) {
    if (isPrescription) {
      if (orderStatus == 9) {
        isLoadingPrescriptionDeliveredOrders = true;
      } else if (orderStatus == 4) {
        isLoadingPrescriptionReadyOrders = true;
      } else if (orderStatus == 3) {
        isLoadingPrescriptionPreparingOrders = true;
      } else if (orderStatus == 2) {
        isLoadingPrescriptionToPrepareOrders = true;
      }
    } else {
      if (orderStatus == 10) {
        isLoadingOtcCancelledOrders = true;
      } else if (orderStatus == 9) {
        isLoadingOtcDeliveredOrders = true;
      } else if (orderStatus == 4) {
        isLoadingOtcReadyOrders = true;
      } else if (orderStatus == 3) {
        isLoadingOtcPreparingOrders = true;
      } else if (orderStatus == 2) {
        isLoadingOtcAcceptedOrders = true;
      } else {
        isLoadingOtcOrders = true;
      }
    }
    ordersLoadError = null;
    update();
    }
    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      } else {
        if (isPrescription) {
          if (orderStatus == 9) {
            isLoadingPrescriptionDeliveredOrders = false;
          } else if (orderStatus == 4) {
            isLoadingPrescriptionReadyOrders = false;
          } else if (orderStatus == 3) {
            isLoadingPrescriptionPreparingOrders = false;
          } else if (orderStatus == 2) {
            isLoadingPrescriptionToPrepareOrders = false;
          }
        } else {
          if (orderStatus == 10) {
            isLoadingOtcCancelledOrders = false;
          } else if (orderStatus == 9) {
            isLoadingOtcDeliveredOrders = false;
          } else if (orderStatus == 4) {
            isLoadingOtcReadyOrders = false;
          } else if (orderStatus == 3) {
            isLoadingOtcPreparingOrders = false;
          } else if (orderStatus == 2) {
            isLoadingOtcAcceptedOrders = false;
          } else {
            isLoadingOtcOrders = false;
          }
        }
        update();
        return;
      }

      final searchKey = keyword ?? searchController.text.trim();
      final queryParams = <String, dynamic>{
        'limit': 10,
        'keyword': searchKey,
        'tab': effectiveTab,
        'status': orderStatus,
      };

      final url = _getPharmacyOrdersUrl(queryParams);
      debugPrint(
        "==================== GET PHARMACY ORDERS ====================",
      );
      debugPrint("API Call: GET $url");
      debugPrint("Endpoint: ${ApiEndPoints.pharmacyOrders}");
      debugPrint("Query: $queryParams");
      debugPrint("Request Body: null (GET request)");

      print("==================== GET PHARMACY ORDERS ====================");
      print("API Call: GET $url");
      print("Endpoint: ${ApiEndPoints.pharmacyOrders}");
      print("Query: $queryParams");
      print("Request Body: null (GET request)");

      final response = await DioClient().get(
        ApiEndPoints.pharmacyOrders,
        query: queryParams,
      );
      // A quiet reload never replaces a list with a refusal, or with an answer
      // older than what the vendor has loaded since.
      if (quiet && (loads != _loads || !_isSuccess(response.data))) return;

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "============================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print("============================================================");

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

      List<PharmacyPendingOrderItem> loaded = [];
      if (dataMap != null &&
          (dataMap['status'] == true ||
              dataMap['status'].toString() == 'true')) {
        final parsedModel = PharmacyPendingOrdersModel.fromJson(dataMap);
        final d = dataMap['data'];
        if (d is Map) {
          final ordersObj = d['orders'];
          if (ordersObj is Map && ordersObj['data'] is List) {
            loaded = (ordersObj['data'] as List)
                .map(
                  (e) => PharmacyPendingOrderItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList();
          } else if (d['data'] is List) {
            loaded = (d['data'] as List)
                .map(
                  (e) => PharmacyPendingOrderItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList();
          } else if (d['orders'] is List) {
            loaded = (d['orders'] as List)
                .map(
                  (e) => PharmacyPendingOrderItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList();
          }
        } else if (dataMap['orders'] is List) {
          loaded = (dataMap['orders'] as List)
              .map(
                (e) => PharmacyPendingOrderItem.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList();
        }

        ordersLoadError = null;
        if (isPrescription) {
          if (orderStatus == 9) {
            prescriptionDeliveredOrdersData = parsedModel;
            prescriptionDeliveredOrdersList = loaded;
          } else if (orderStatus == 4) {
            prescriptionReadyOrdersData = parsedModel;
            prescriptionReadyOrdersList = loaded;
          } else if (orderStatus == 3) {
            prescriptionPreparingOrdersData = parsedModel;
            prescriptionPreparingOrdersList = loaded;
          } else if (orderStatus == 2) {
            prescriptionToPrepareOrdersData = parsedModel;
            // A paid prescription order arrives as status 1 and was in no
            // tab (V-B11): list it first here, to accept.
            prescriptionToPrepareOrdersList = [
              ...await _fetchOrderItems({...queryParams, 'status': 1}),
              ...loaded,
            ];
          }
        } else {
          if (orderStatus == 10) {
            otcCancelledOrdersData = parsedModel;
            otcCancelledOrdersList = loaded;
          } else if (orderStatus == 9) {
            otcDeliveredOrdersData = parsedModel;
            otcDeliveredOrdersList = loaded;
          } else if (orderStatus == 4) {
            otcReadyOrdersData = parsedModel;
            otcReadyOrdersList = loaded;
          } else if (orderStatus == 3) {
            otcPreparingOrdersData = parsedModel;
            otcPreparingOrdersList = loaded;
          } else if (orderStatus == 2) {
            otcAcceptedOrdersData = parsedModel;
            otcAcceptedOrdersList = loaded;
          } else {
            otcOrdersData = parsedModel;
            otcOrdersList = loaded;
          }
        }
      } else {
        if (isPrescription) {
          if (orderStatus == 9) {
            prescriptionDeliveredOrdersData = null;
            prescriptionDeliveredOrdersList = [];
          } else if (orderStatus == 4) {
            prescriptionReadyOrdersData = null;
            prescriptionReadyOrdersList = [];
          } else if (orderStatus == 3) {
            prescriptionPreparingOrdersData = null;
            prescriptionPreparingOrdersList = [];
          } else if (orderStatus == 2) {
            prescriptionToPrepareOrdersData = null;
            prescriptionToPrepareOrdersList = [];
          }
        } else {
          if (orderStatus == 10) {
            otcCancelledOrdersData = null;
            otcCancelledOrdersList = [];
          } else if (orderStatus == 9) {
            otcDeliveredOrdersData = null;
            otcDeliveredOrdersList = [];
          } else if (orderStatus == 4) {
            otcReadyOrdersData = null;
            otcReadyOrdersList = [];
          } else if (orderStatus == 3) {
            otcPreparingOrdersData = null;
            otcPreparingOrdersList = [];
          } else if (orderStatus == 2) {
            otcAcceptedOrdersData = null;
            otcAcceptedOrdersList = [];
          } else {
            otcOrdersData = null;
            otcOrdersList = [];
          }
        }
      }
    } catch (e) {
      if (quiet) return;
      debugPrint(
        "==================== GET PHARMACY ORDERS ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "==================================================================",
      );

      ordersLoadError = friendlyError(e);
      print(
        "==================== GET PHARMACY ORDERS ERROR ====================",
      );
      print("Error: $e");
      print(
        "==================================================================",
      );
      if (isPrescription) {
        if (orderStatus == 9) {
          prescriptionDeliveredOrdersList = [];
          prescriptionDeliveredOrdersData = null;
        } else if (orderStatus == 4) {
          prescriptionReadyOrdersList = [];
          prescriptionReadyOrdersData = null;
        } else if (orderStatus == 3) {
          prescriptionPreparingOrdersList = [];
          prescriptionPreparingOrdersData = null;
        } else if (orderStatus == 2) {
          prescriptionToPrepareOrdersList = [];
          prescriptionToPrepareOrdersData = null;
        }
      } else {
        if (orderStatus == 10) {
          otcCancelledOrdersList = [];
          otcCancelledOrdersData = null;
        } else if (orderStatus == 9) {
          otcDeliveredOrdersList = [];
          otcDeliveredOrdersData = null;
        } else if (orderStatus == 4) {
          otcReadyOrdersList = [];
          otcReadyOrdersData = null;
        } else if (orderStatus == 3) {
          otcPreparingOrdersList = [];
          otcPreparingOrdersData = null;
        } else if (orderStatus == 2) {
          otcAcceptedOrdersList = [];
          otcAcceptedOrdersData = null;
        } else {
          otcOrdersList = [];
          otcOrdersData = null;
        }
      }
    } finally {
      if (!quiet) {
      if (isPrescription) {
        if (orderStatus == 9) {
          isLoadingPrescriptionDeliveredOrders = false;
        } else if (orderStatus == 4) {
          isLoadingPrescriptionReadyOrders = false;
        } else if (orderStatus == 3) {
          isLoadingPrescriptionPreparingOrders = false;
        } else if (orderStatus == 2) {
          isLoadingPrescriptionToPrepareOrders = false;
        }
      } else {
        if (orderStatus == 10) {
          isLoadingOtcCancelledOrders = false;
        } else if (orderStatus == 9) {
          isLoadingOtcDeliveredOrders = false;
        } else if (orderStatus == 4) {
          isLoadingOtcReadyOrders = false;
        } else if (orderStatus == 3) {
          isLoadingOtcPreparingOrders = false;
        } else if (orderStatus == 2) {
          isLoadingOtcAcceptedOrders = false;
        } else {
          isLoadingOtcOrders = false;
        }
      }
      }
      update();
    }
  }

  String _getReviewPharmacyPrescriptionUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.reviewPharmacyPrescription
        .trim()
        .replaceFirst(RegExp(r'^/'), '');
    final cleanEndpoint = endpoint.startsWith('vendorapp/')
        ? endpoint
        : 'vendorapp/$endpoint';
    var url = '$base/$cleanEndpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  Future<bool> reviewPharmacyPrescription(
    dynamic prescriptionId, {
    BuildContext? context,
  }) async {
    if (prescriptionId == null) return false;
    final parsedId = (prescriptionId is int)
        ? prescriptionId
        : int.tryParse(prescriptionId.toString());
    if (parsedId == null) return false;

    isReviewingPrescription = true;
    reviewingPrescriptionId = parsedId;
    update();

    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      }

      final formData = FormData.fromMap({'prescription_id': parsedId});

      final url = _getReviewPharmacyPrescriptionUrl();
      debugPrint(
        "==================== REVIEW PHARMACY PRESCRIPTION ====================",
      );
      debugPrint("API Call: POST $url");
      debugPrint("Endpoint: ${ApiEndPoints.reviewPharmacyPrescription}");
      debugPrint("Body: {'prescription_id': $parsedId}");

      print(
        "==================== REVIEW PHARMACY PRESCRIPTION ====================",
      );
      print("API Call: POST $url");
      print("Endpoint: ${ApiEndPoints.reviewPharmacyPrescription}");
      print("Body: {'prescription_id': $parsedId}");

      final response = await DioClient().post(
        ApiEndPoints.reviewPharmacyPrescription,
        body: formData,
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "=====================================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print(
        "=====================================================================",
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

      final isSuccess = dataMap != null
          ? (dataMap['status'] == true ||
                dataMap['status'].toString() == 'true')
          : (response.statusCode == 200);

      String? message = _serverMessage(dataMap?['message']);
      message ??= (isSuccess
          ? S.current.pharmacyMsgUnderReview
          : S.current.pharmacyMsgReviewFailed);

      if (context != null && context.mounted) {
        showToast(context, message);
      } else {
        Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }

      if (isSuccess) {
        await fetchPharmacyPrescriptions();
        await fetchPharmacyPrescriptions(status: 'under_review');
        await fetchPharmacyPrescriptions(status: 'reviewed');
        await fetchPharmacyHome();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint(
        "==================== REVIEW PHARMACY PRESCRIPTION ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "===========================================================================",
      );

      print(
        "==================== REVIEW PHARMACY PRESCRIPTION ERROR ====================",
      );
      print("Error: $e");
      print(
        "===========================================================================",
      );

      final errorMsg = friendlyError(e);
      if (context != null && context.mounted) {
        showToast(context, errorMsg);
      } else {
        Fluttertoast.showToast(
          msg: errorMsg,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
      return false;
    } finally {
      isReviewingPrescription = false;
      reviewingPrescriptionId = null;
      update();
    }
  }

  String _getMarkPharmacyPrescriptionReviewedUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.markPharmacyPrescriptionReviewed
        .trim()
        .replaceFirst(RegExp(r'^/'), '');
    final cleanEndpoint = endpoint.startsWith('vendorapp/')
        ? endpoint
        : 'vendorapp/$endpoint';
    var url = '$base/$cleanEndpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  Future<bool> markPharmacyPrescriptionReviewed(
    dynamic prescriptionId, {
    BuildContext? context,
  }) async {
    if (prescriptionId == null) return false;
    final parsedId = (prescriptionId is int)
        ? prescriptionId
        : int.tryParse(prescriptionId.toString());
    if (parsedId == null) return false;

    isMarkingPrescriptionReviewed = true;
    markingPrescriptionReviewedId = parsedId;
    update();

    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      }

      final formData = FormData.fromMap({'prescription_id': parsedId});

      final url = _getMarkPharmacyPrescriptionReviewedUrl();
      debugPrint(
        "==================== MARK PHARMACY PRESCRIPTION REVIEWED ====================",
      );
      debugPrint("API Call: POST $url");
      debugPrint("Endpoint: ${ApiEndPoints.markPharmacyPrescriptionReviewed}");
      debugPrint("Body: {'prescription_id': $parsedId}");

      print(
        "==================== MARK PHARMACY PRESCRIPTION REVIEWED ====================",
      );
      print("API Call: POST $url");
      print("Endpoint: ${ApiEndPoints.markPharmacyPrescriptionReviewed}");
      print("Body: {'prescription_id': $parsedId}");

      final response = await DioClient().post(
        ApiEndPoints.markPharmacyPrescriptionReviewed,
        body: formData,
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "============================================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print(
        "============================================================================",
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

      final isSuccess = dataMap != null
          ? (dataMap['status'] == true ||
                dataMap['status'].toString() == 'true')
          : (response.statusCode == 200);

      String? message = _serverMessage(dataMap?['message']);
      message ??= (isSuccess
          ? S.current.pharmacyMsgReviewed
          : S.current.pharmacyMsgReviewedFailed);

      if (context != null && context.mounted) {
        showToast(context, message);
      } else {
        Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }

      if (isSuccess) {
        await fetchPharmacyPrescriptions();
        await fetchPharmacyPrescriptions(status: 'under_review');
        await fetchPharmacyPrescriptions(status: 'reviewed');
        await fetchPharmacyOrders(tab: 'prescription', status: 2);
        await fetchPharmacyHome();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint(
        "==================== MARK PHARMACY PRESCRIPTION REVIEWED ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "==================================================================================",
      );

      print(
        "==================== MARK PHARMACY PRESCRIPTION REVIEWED ERROR ====================",
      );
      print("Error: $e");
      print(
        "==================================================================================",
      );

      final errorMsg = friendlyError(e);
      if (context != null && context.mounted) {
        showToast(context, errorMsg);
      } else {
        Fluttertoast.showToast(
          msg: errorMsg,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
      return false;
    } finally {
      isMarkingPrescriptionReviewed = false;
      markingPrescriptionReviewedId = null;
      update();
    }
  }

  String _getRejectPharmacyPrescriptionUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.rejectPharmacyPrescription
        .trim()
        .replaceFirst(RegExp(r'^/'), '');
    final cleanEndpoint = endpoint.startsWith('vendorapp/')
        ? endpoint
        : 'vendorapp/$endpoint';
    var url = '$base/$cleanEndpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  /// [note]: the reason picked in the Reject sheet (server field `note`).
  Future<bool> rejectPharmacyPrescription(
    dynamic prescriptionId, {
    BuildContext? context,
    String? note,
  }) async {
    if (prescriptionId == null) return false;
    final parsedId = (prescriptionId is int)
        ? prescriptionId
        : int.tryParse(prescriptionId.toString());
    if (parsedId == null) return false;

    isRejectingPrescription = true;
    rejectingPrescriptionId = parsedId;
    update();

    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      }

      final formData = FormData.fromMap({
        'prescription_id': parsedId,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      });

      final url = _getRejectPharmacyPrescriptionUrl();
      debugPrint(
        "==================== REJECT PHARMACY PRESCRIPTION ====================",
      );
      debugPrint("API Call: POST $url");
      debugPrint("Endpoint: ${ApiEndPoints.rejectPharmacyPrescription}");
      debugPrint("Body: {'prescription_id': $parsedId}");

      print(
        "==================== REJECT PHARMACY PRESCRIPTION ====================",
      );
      print("API Call: POST $url");
      print("Endpoint: ${ApiEndPoints.rejectPharmacyPrescription}");
      print("Body: {'prescription_id': $parsedId}");

      final response = await DioClient().post(
        ApiEndPoints.rejectPharmacyPrescription,
        body: formData,
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "=====================================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print(
        "=====================================================================",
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

      final isSuccess = dataMap != null
          ? (dataMap['status'] == true ||
                dataMap['status'].toString() == 'true')
          : (response.statusCode == 200);

      String? message = _serverMessage(dataMap?['message']);
      message ??= (isSuccess
          ? S.current.pharmacyMsgRejected
          : S.current.pharmacyMsgRejectFailed);

      if (context != null && context.mounted) {
        showToast(context, message);
      } else {
        Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }

      if (isSuccess) {
        prescriptionsList.removeWhere(
          (item) => (item.prescriptionId ?? item.id) == parsedId,
        );
        underReviewPrescriptionsList.removeWhere(
          (item) => (item.prescriptionId ?? item.id) == parsedId,
        );
        reviewedPrescriptionsList.removeWhere(
          (item) => (item.prescriptionId ?? item.id) == parsedId,
        );
        update();

        await fetchPharmacyPrescriptions();
        await fetchPharmacyPrescriptions(status: 'under_review');
        await fetchPharmacyPrescriptions(status: 'reviewed');
        await fetchPharmacyHome();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint(
        "==================== REJECT PHARMACY PRESCRIPTION ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "===========================================================================",
      );

      print(
        "==================== REJECT PHARMACY PRESCRIPTION ERROR ====================",
      );
      print("Error: $e");
      print(
        "===========================================================================",
      );

      final errorMsg = friendlyError(e);
      if (context != null && context.mounted) {
        showToast(context, errorMsg);
      } else {
        Fluttertoast.showToast(
          msg: errorMsg,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
      return false;
    } finally {
      isRejectingPrescription = false;
      rejectingPrescriptionId = null;
      update();
    }
  }

  String _getSubmitPharmacyPrescriptionQuoteUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.submitPharmacyPrescriptionQuote
        .trim()
        .replaceFirst(RegExp(r'^/'), '');
    final cleanEndpoint = endpoint.startsWith('vendorapp/')
        ? endpoint
        : 'vendorapp/$endpoint';
    var url = '$base/$cleanEndpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  Future<bool> submitPharmacyPrescriptionQuote({
    required dynamic prescriptionId,
    required dynamic quoteAmount,
    required dynamic items,
    required String quoteExpiresAt,
    BuildContext? context,
  }) async {
    if (prescriptionId == null) return false;
    final parsedId = (prescriptionId is int)
        ? prescriptionId
        : int.tryParse(prescriptionId.toString());
    if (parsedId == null) return false;

    isSubmittingQuote = true;
    submittingQuotePrescriptionId = parsedId;
    update();

    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      }

      final itemsStr = items is String ? items : jsonEncode(items);

      final formData = FormData.fromMap({
        'prescription_id': parsedId,
        'quote_amount': quoteAmount,
        'items': itemsStr,
        'quote_expires_at': quoteExpiresAt,
      });

      final url = _getSubmitPharmacyPrescriptionQuoteUrl();
      debugPrint(
        "==================== SUBMIT PHARMACY PRESCRIPTION QUOTE ====================",
      );
      debugPrint("API Call: POST $url");
      debugPrint("Endpoint: ${ApiEndPoints.submitPharmacyPrescriptionQuote}");
      debugPrint(
        "Body: {'prescription_id': $parsedId, 'quote_amount': $quoteAmount, 'items': $itemsStr, 'quote_expires_at': $quoteExpiresAt}",
      );

      print(
        "==================== SUBMIT PHARMACY PRESCRIPTION QUOTE ====================",
      );
      print("API Call: POST $url");
      print("Endpoint: ${ApiEndPoints.submitPharmacyPrescriptionQuote}");
      print(
        "Body: {'prescription_id': $parsedId, 'quote_amount': $quoteAmount, 'items': $itemsStr, 'quote_expires_at': $quoteExpiresAt}",
      );

      final response = await DioClient().post(
        ApiEndPoints.submitPharmacyPrescriptionQuote,
        body: formData,
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "============================================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print(
        "============================================================================",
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

      final isSuccess = dataMap != null
          ? (dataMap['status'] == true ||
                dataMap['status'].toString() == 'true')
          : (response.statusCode == 200);

      String? message = _serverMessage(dataMap?['message']);
      message ??= (isSuccess
          ? S.current.pharmacyMsgQuoteSent
          : S.current.pharmacyMsgQuoteFailed);

      if (context != null && context.mounted) {
        showToast(context, message);
      } else {
        Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }

      if (isSuccess) {
        await fetchPharmacyPrescriptions();
        await fetchPharmacyPrescriptions(status: 'under_review');
        await fetchPharmacyPrescriptions(status: 'reviewed');
        await fetchPharmacyPrescriptions(status: 'quoted');
        await fetchPharmacyOrders(tab: 'prescription', status: 2);
        await fetchPharmacyHome();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint(
        "==================== SUBMIT PHARMACY PRESCRIPTION QUOTE ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "==================================================================================",
      );

      print(
        "==================== SUBMIT PHARMACY PRESCRIPTION QUOTE ERROR ====================",
      );
      print("Error: $e");
      print(
        "==================================================================================",
      );

      final errorMsg = friendlyError(e);
      if (context != null && context.mounted) {
        showToast(context, errorMsg);
      } else {
        Fluttertoast.showToast(
          msg: errorMsg,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
      return false;
    } finally {
      isSubmittingQuote = false;
      submittingQuotePrescriptionId = null;
      update();
    }
  }

  String _getAcceptPharmacyOrderUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.acceptPharmacyOrder.trim().replaceFirst(
      RegExp(r'^/'),
      '',
    );
    final cleanEndpoint = endpoint.startsWith('vendorapp/')
        ? endpoint
        : 'vendorapp/$endpoint';
    var url = '$base/$cleanEndpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  Future<bool> acceptPharmacyOrder(
    dynamic orderId, {
    BuildContext? context,
  }) async {
    if (orderId == null) return false;
    final parsedId = (orderId is int)
        ? orderId
        : int.tryParse(orderId.toString());
    if (parsedId == null) return false;

    isAcceptingOrder = true;
    acceptingOrderId = parsedId;
    update();

    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      }

      final queryParams = <String, dynamic>{'order_id': parsedId};

      final url = _getAcceptPharmacyOrderUrl(queryParams);
      debugPrint(
        "==================== ACCEPT PHARMACY ORDER ====================",
      );
      debugPrint("API Call: GET $url");
      debugPrint("Endpoint: ${ApiEndPoints.acceptPharmacyOrder}");
      debugPrint("Query: $queryParams");
      debugPrint("Request Body: null (GET request)");

      print("==================== ACCEPT PHARMACY ORDER ====================");
      print("API Call: GET $url");
      print("Endpoint: ${ApiEndPoints.acceptPharmacyOrder}");
      print("Query: $queryParams");
      print("Request Body: null (GET request)");

      final response = await DioClient().get(
        ApiEndPoints.acceptPharmacyOrder,
        query: queryParams,
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "==============================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print("==============================================================");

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

      final isSuccess = dataMap != null
          ? (dataMap['status'] == true ||
                dataMap['status'].toString() == 'true')
          : (response.statusCode == 200);

      final message =
          _serverMessage(dataMap?['message']) ??
          (isSuccess
              ? S.current.pharmacyMsgOrderAccepted
              : S.current.pharmacyMsgAcceptFailed);

      if (context != null && context.mounted) {
        showToast(context, message);
      } else {
        Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }

      if (isSuccess) {
        await fetchPharmacyOrders(status: 1);
        await fetchPharmacyOrders(status: 2);
        await fetchPharmacyHome();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint(
        "==================== ACCEPT PHARMACY ORDER ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "====================================================================",
      );
      print(
        "==================== ACCEPT PHARMACY ORDER ERROR ====================",
      );
      print("Error: $e");
      print(
        "====================================================================",
      );

      final errorMsg = friendlyError(e);
      if (context != null && context.mounted) {
        showToast(context, errorMsg);
      } else {
        Fluttertoast.showToast(
          msg: errorMsg,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
      return false;
    } finally {
      isAcceptingOrder = false;
      acceptingOrderId = null;
      update();
    }
  }

  String _getCancelPharmacyOrderUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.cancelPharmacyOrder.trim().replaceFirst(
      RegExp(r'^/'),
      '',
    );
    final cleanEndpoint = endpoint.startsWith('vendorapp/')
        ? endpoint
        : 'vendorapp/$endpoint';
    var url = '$base/$cleanEndpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  Future<bool> cancelPharmacyOrder(
    dynamic orderId, {
    bool isPrescription = false,
    dynamic prescriptionId,
    BuildContext? context,
    String? reason,
  }) async {
    final targetId = prescriptionId ?? orderId;
    if (targetId == null) return false;
    final parsedId = (targetId is int)
        ? targetId
        : int.tryParse(targetId.toString());
    if (parsedId == null) return false;

    isCancellingOrder = true;
    cancellingOrderId = parsedId;
    update();

    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      }

      final queryParams = <String, dynamic>{
        if (isPrescription || prescriptionId != null)
          'prescription_id': parsedId
        else
          'order_id': parsedId,
        // The Reject sheet's reason (cancelPharmacyOrder `reason`).
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      };

      final url = _getCancelPharmacyOrderUrl(queryParams);
      debugPrint(
        "==================== CANCEL PHARMACY ORDER ====================",
      );
      debugPrint("API Call: GET $url");
      debugPrint("Endpoint: ${ApiEndPoints.cancelPharmacyOrder}");
      debugPrint("Query: $queryParams");
      debugPrint("Request Body: null (GET request)");

      print("==================== CANCEL PHARMACY ORDER ====================");
      print("API Call: GET $url");
      print("Endpoint: ${ApiEndPoints.cancelPharmacyOrder}");
      print("Query: $queryParams");
      print("Request Body: null (GET request)");

      final response = await DioClient().get(
        ApiEndPoints.cancelPharmacyOrder,
        query: queryParams,
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "==============================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print("==============================================================");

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

      final isSuccess = dataMap != null
          ? (dataMap['status'] == true ||
                dataMap['status'].toString() == 'true')
          : (response.statusCode == 200);

      String? message = _serverMessage(dataMap?['message']);
      message ??= (isSuccess
          ? (isPrescription || prescriptionId != null
                ? S.current.pharmacyMsgPrescriptionCancelled
                : S.current.pharmacyMsgOrderCancelled)
          : (isPrescription || prescriptionId != null
                ? S.current.pharmacyMsgCancelPrescriptionFailed
                : S.current.pharmacyMsgCancelOrderFailed));

      if (context != null && context.mounted) {
        showToast(context, message);
      } else {
        Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }

      if (isSuccess) {
        if (isPrescription || prescriptionId != null) {
          await fetchPharmacyPrescriptions();
          await fetchPharmacyPrescriptions(status: 'under_review');
          await fetchPharmacyPrescriptions(status: 'reviewed');
        } else {
          await fetchPharmacyOrders(status: 1);
          await fetchPharmacyOrders(status: 10);
        }
        await fetchPharmacyHome();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint(
        "==================== CANCEL PHARMACY ORDER ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "====================================================================",
      );
      print(
        "==================== CANCEL PHARMACY ORDER ERROR ====================",
      );
      print("Error: $e");
      print(
        "====================================================================",
      );

      final errorMsg = friendlyError(e);
      if (context != null && context.mounted) {
        showToast(context, errorMsg);
      } else {
        Fluttertoast.showToast(
          msg: errorMsg,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
      return false;
    } finally {
      isCancellingOrder = false;
      cancellingOrderId = null;
      update();
    }
  }

  String _getPreparePharmacyOrderUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.preparePharmacyOrder.trim().replaceFirst(
      RegExp(r'^/'),
      '',
    );
    final cleanEndpoint = endpoint.startsWith('vendorapp/')
        ? endpoint
        : 'vendorapp/$endpoint';
    var url = '$base/$cleanEndpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  Future<bool> preparePharmacyOrder(
    dynamic orderId, {
    BuildContext? context,
  }) async {
    if (orderId == null) return false;
    final parsedId = (orderId is int)
        ? orderId
        : int.tryParse(orderId.toString());
    if (parsedId == null) return false;

    isPreparingOrder = true;
    preparingOrderId = parsedId;
    update();

    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      }

      final queryParams = <String, dynamic>{'order_id': parsedId};

      final url = _getPreparePharmacyOrderUrl(queryParams);
      debugPrint(
        "==================== PREPARE PHARMACY ORDER ====================",
      );
      debugPrint("API Call: GET $url");
      debugPrint("Endpoint: ${ApiEndPoints.preparePharmacyOrder}");
      debugPrint("Query: $queryParams");
      debugPrint("Request Body: null (GET request)");

      print("==================== PREPARE PHARMACY ORDER ====================");
      print("API Call: GET $url");
      print("Endpoint: ${ApiEndPoints.preparePharmacyOrder}");
      print("Query: $queryParams");
      print("Request Body: null (GET request)");

      final response = await DioClient().get(
        ApiEndPoints.preparePharmacyOrder,
        query: queryParams,
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "==============================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print("==============================================================");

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

      final isSuccess = dataMap != null
          ? (dataMap['status'] == true ||
                dataMap['status'].toString() == 'true')
          : (response.statusCode == 200);

      final message =
          _serverMessage(dataMap?['message']) ??
          (isSuccess ? S.current.pharmacyMsgPreparing : S.current.pharmacyMsgPrepareFailed);

      if (context != null && context.mounted) {
        showToast(context, message);
      } else {
        Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }

      if (isSuccess) {
        await fetchPharmacyOrders(status: 2);
        await fetchPharmacyOrders(status: 3);
        await fetchPharmacyHome();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint(
        "==================== PREPARE PHARMACY ORDER ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "====================================================================",
      );
      print(
        "==================== PREPARE PHARMACY ORDER ERROR ====================",
      );
      print("Error: $e");
      print(
        "====================================================================",
      );

      final errorMsg = friendlyError(e);
      if (context != null && context.mounted) {
        showToast(context, errorMsg);
      } else {
        Fluttertoast.showToast(
          msg: errorMsg,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
      return false;
    } finally {
      isPreparingOrder = false;
      preparingOrderId = null;
      update();
    }
  }

  String _getMarkAsReadyPharmacyOrderUrl([Map<String, dynamic>? query]) {
    final rawBase = ApiConfigs.BASE_URL.trim();
    final base = rawBase.endsWith('/')
        ? rawBase.substring(0, rawBase.length - 1)
        : rawBase;
    final endpoint = ApiEndPoints.markAsReadyPharmacyOrder.trim().replaceFirst(
      RegExp(r'^/'),
      '',
    );
    final cleanEndpoint = endpoint.startsWith('vendorapp/')
        ? endpoint
        : 'vendorapp/$endpoint';
    var url = '$base/$cleanEndpoint';
    if (query != null && query.isNotEmpty) {
      final queryString = query.entries
          .map(
            (e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value?.toString() ?? '')}',
          )
          .join('&');
      url = '$url?$queryString';
    }
    return url;
  }

  Future<bool> markAsReadyPharmacyOrder(
    dynamic orderId, {
    BuildContext? context,
  }) async {
    if (orderId == null) return false;
    final parsedId = (orderId is int)
        ? orderId
        : int.tryParse(orderId.toString());
    if (parsedId == null) return false;

    isMarkingReadyOrder = true;
    markingReadyOrderId = parsedId;
    update();

    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isNotEmpty) {
        DioClient().updateToken(token);
      }

      final queryParams = <String, dynamic>{'order_id': parsedId};

      final url = _getMarkAsReadyPharmacyOrderUrl(queryParams);
      debugPrint(
        "==================== MARK AS READY PHARMACY ORDER ====================",
      );
      debugPrint("API Call: GET $url");
      debugPrint("Endpoint: ${ApiEndPoints.markAsReadyPharmacyOrder}");
      debugPrint("Query: $queryParams");
      debugPrint("Request Body: null (GET request)");

      print(
        "==================== MARK AS READY PHARMACY ORDER ====================",
      );
      print("API Call: GET $url");
      print("Endpoint: ${ApiEndPoints.markAsReadyPharmacyOrder}");
      print("Query: $queryParams");
      print("Request Body: null (GET request)");

      final response = await DioClient().get(
        ApiEndPoints.markAsReadyPharmacyOrder,
        query: queryParams,
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "==============================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print("==============================================================");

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

      final isSuccess = dataMap != null
          ? (dataMap['status'] == true ||
                dataMap['status'].toString() == 'true')
          : (response.statusCode == 200);

      final message =
          _serverMessage(dataMap?['message']) ??
          (isSuccess
              ? S.current.pharmacyMsgReady
              : S.current.pharmacyMsgReadyFailed);

      if (context != null && context.mounted) {
        showToast(context, message);
      } else {
        Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }

      if (isSuccess) {
        await fetchPharmacyOrders(status: 3);
        await fetchPharmacyOrders(status: 4);
        await fetchPharmacyHome();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint(
        "==================== MARK AS READY PHARMACY ORDER ERROR ====================",
      );
      debugPrint("Error: $e");
      debugPrint(
        "====================================================================",
      );
      print(
        "==================== MARK AS READY PHARMACY ORDER ERROR ====================",
      );
      print("Error: $e");
      print(
        "====================================================================",
      );

      final errorMsg = friendlyError(e);
      if (context != null && context.mounted) {
        showToast(context, errorMsg);
      } else {
        Fluttertoast.showToast(
          msg: errorMsg,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
      return false;
    } finally {
      isMarkingReadyOrder = false;
      markingReadyOrderId = null;
      update();
    }
  }

  void selectOrderType(int index) {
    selectedOrderType = index;
    selectedFilterIndex = 0;
    update();
    if (!isOtcTab && selectedFilterIndex == 0) {
      fetchPharmacyPrescriptions();
      fetchPharmacyHome();
    } else if (isOtcTab && selectedFilterIndex == 0) {
      fetchPharmacyOrders(status: 1);
      fetchPharmacyHome();
    } else {
      fetchPharmacyHome();
    }
  }

  void selectFilter(int index) {
    selectedFilterIndex = index;
    update();
    if (!isOtcTab && selectedFilterIndex == 0) {
      fetchPharmacyPrescriptions();
      fetchPharmacyHome();
    } else if (!isOtcTab && selectedFilterIndex == 1) {
      fetchPharmacyPrescriptions(status: 'under_review');
      fetchPharmacyHome();
    } else if (!isOtcTab && selectedFilterIndex == 2) {
      fetchPharmacyPrescriptions(status: 'reviewed');
      fetchPharmacyHome();
    } else if (!isOtcTab && selectedFilterIndex == 3) {
      fetchPharmacyPrescriptions(status: 'quoted');
      fetchPharmacyHome();
    } else if (!isOtcTab && selectedFilterIndex == 4) {
      fetchPharmacyOrders(tab: 'prescription', status: 2);
      fetchPharmacyHome();
    } else if (!isOtcTab && selectedFilterIndex == 5) {
      fetchPharmacyOrders(tab: 'prescription', status: 3);
      fetchPharmacyHome();
    } else if (!isOtcTab && selectedFilterIndex == 6) {
      fetchPharmacyOrders(tab: 'prescription', status: 4);
      fetchPharmacyHome();
    } else if (!isOtcTab && selectedFilterIndex == 7) {
      fetchPharmacyOrders(tab: 'prescription', status: 9);
      fetchPharmacyHome();
    } else if (isOtcTab && selectedFilterIndex == 0) {
      fetchPharmacyOrders(status: 1);
      fetchPharmacyHome();
    } else if (isOtcTab && selectedFilterIndex == 1) {
      fetchPharmacyOrders(status: 2);
      fetchPharmacyHome();
    } else if (isOtcTab && selectedFilterIndex == 2) {
      fetchPharmacyOrders(status: 3);
      fetchPharmacyHome();
    } else if (isOtcTab && selectedFilterIndex == 3) {
      fetchPharmacyOrders(status: 4);
      fetchPharmacyHome();
    } else if (isOtcTab && selectedFilterIndex == 4) {
      fetchPharmacyOrders(status: 9);
      fetchPharmacyHome();
    } else if (isOtcTab && selectedFilterIndex == 5) {
      fetchPharmacyOrders(status: 10);
      fetchPharmacyHome();
    } else {
      fetchPharmacyHome();
    }
  }

  /// After "Send quote": the prescription is now quoted, so open the
  /// Awaiting Payment chip. It opened Review Completed, where the
  /// prescription no longer is (retest 6 Nov, VA-24).
  void showAwaitingPayment() {
    bottomNavIndex = 0;
    selectedOrderType = 0;
    selectedFilterIndex = 3;
    update();
    fetchPharmacyPrescriptions(status: 'quoted');
    fetchPharmacyHome();
  }

  /// The server's `message` in the app language (`message_ar` / `_fr`),
  /// falling back to `message_en`: toasts were always English (test day
  /// V17). Accepts a string, a list or the `{message_en, ...}` map.
  String? _serverMessage(dynamic m) {
    String? pick(dynamic v) {
      if (v is List) return v.isEmpty ? null : v.first?.toString();
      final s = v?.toString().trim();
      return (s == null || s.isEmpty) ? null : s;
    }

    // Server text only in the app language: in Arabic or French, English
    // from the server falls back to the app's own text (as V17 did for
    // restaurant / grocery).
    final lang = LocalizationService.currentLanguageCode;
    if (m is Map) return pick(m['message_$lang']);
    return lang == 'en' ? pick(m) : null;
  }

  /// Reloads the list the vendor is looking at (tab + status filter) and the
  /// home counters. Called when coming back from Order Details / Create
  /// Quotation, where the card's status may have changed (Mark as Reviewed,
  /// quote sent, accept...): the list kept showing the old state (test day
  /// V18).
  Future<void> refreshVisibleList({bool quiet = false}) async {
    const prescriptionStatuses = ['', 'under_review', 'reviewed', 'quoted'];
    const prescriptionOrderStatuses = [2, 3, 4, 9];
    const otcOrderStatuses = [1, 2, 3, 4, 9, 10];
    final i = selectedFilterIndex;
    if (!isOtcTab && i < prescriptionStatuses.length) {
      final status = prescriptionStatuses[i];
      await fetchPharmacyPrescriptions(
        status: status.isEmpty ? null : status,
        quiet: quiet,
      );
    } else if (!isOtcTab && i - 4 < prescriptionOrderStatuses.length) {
      await fetchPharmacyOrders(
        tab: 'prescription',
        status: prescriptionOrderStatuses[i - 4],
        quiet: quiet,
      );
    } else if (isOtcTab && i < otcOrderStatuses.length) {
      await fetchPharmacyOrders(status: otcOrderStatuses[i], quiet: quiet);
    }
    await fetchPharmacyHome(quiet: quiet);
  }

  /// The list on screen, the counters, and the chip where orders arrive on
  /// their own: a prescription the customer paid moves from Awaiting Payment
  /// to To Prepare, and a new OTC order lands in New Orders.
  Future<void> refreshQuietly() async {
    await Future.wait([
      refreshVisibleList(quiet: true),
      if (!isOtcTab && selectedFilterIndex != 4)
        fetchPharmacyOrders(tab: 'prescription', status: 2, quiet: true),
      if (isOtcTab && selectedFilterIndex != 0)
        fetchPharmacyOrders(status: 1, quiet: true),
    ]);
  }

  /// Today's hours from home `screen.welcome` (as the water home reads
  /// them); null when the server sends none, and the line is hidden.
  String? get storeTimings {
    final welcome = rawScreen?['welcome'];
    if (welcome is! Map) return null;
    String? text(dynamic v) {
      final t = v?.toString().trim();
      return (t == null || t.isEmpty || t == 'null') ? null : t;
    }
    // The server sends 'timings' as a list of {open_time, close_time}; it was
    // printed raw ("[{open_time: 00:00, close_time: 23:59}]", device 6 Nov).
    final raw = welcome['timings'];
    if (raw is List) {
      final slots = <String>[];
      for (final t in raw) {
        if (t is! Map) continue;
        final o = text(t['open_time']);
        final c = text(t['close_time']);
        if (o != null && c != null) slots.add('$o - $c');
      }
      if (slots.isNotEmpty) {
        final first = slots.first.split(' - ');
        return [S.current.waterTodayTimings(first[0], first[1]), ...slots.skip(1)].join(', ');
      }
    } else {
      final timings = text(raw);
      if (timings != null) return timings;
    }
    final open = text(welcome['opening_time']);
    final close = text(welcome['closing_time']);
    return open != null && close != null ? S.current.waterTodayTimings(open, close) : null;
  }

  void toggleStore(bool value) {
    isStoreOpen = value;
    update();
  }

  Future<void> fetchUnreadChatCount() async {
    try {
      final token = (await getSavedObject("token"))?.toString() ?? "";
      if (token.isEmpty || token == "null") return;
      DioClient().updateToken(token);

      String base = ApiConfigs.BASE_URL.trim();
      if (base.endsWith('/')) base = base.substring(0, base.length - 1);
      final cleanEndpoint = ApiEndPoints.totalUnreadMessagesCount.replaceFirst(
        RegExp(r'^/'),
        '',
      );
      final fullUrl = "$base/$cleanEndpoint";

      final headers = <String, dynamic>{
        "Accept": "application/json",
        "Authorization": "Bearer $token",
      };

      debugPrint(
        "==================== GET VENDOR CHAT TOTAL UNREAD MESSAGES COUNT ====================",
      );
      debugPrint("API Call: GET $fullUrl");
      debugPrint("Header: $headers");

      print(
        "==================== GET VENDOR CHAT TOTAL UNREAD MESSAGES COUNT ====================",
      );
      print("API Call: GET $fullUrl");
      print("Header: $headers");

      final response = await DioClient().get(
        ApiEndPoints.totalUnreadMessagesCount,
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");
      debugPrint(
        "====================================================================================",
      );

      print("Response Status Code: ${response.statusCode}");
      print("Response Body: ${response.data}");
      print(
        "====================================================================================",
      );

      if (response.data != null &&
          response.data is Map &&
          response.data['status'] == true) {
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

  void onBottomNavSelect(int index) {
    if (index == bottomNavIndex) return;
    bottomNavIndex = index;
    fetchUnreadChatCount();
    if (index == 0 || index == 1) {
      selectedOrderType = 0;
      selectedFilterIndex = 0;
      fetchPharmacyPrescriptions();
      fetchPharmacyPrescriptions(status: 'under_review');
      fetchPharmacyPrescriptions(status: 'reviewed');
      fetchPharmacyPrescriptions(status: 'quoted');
      fetchPharmacyOrders(tab: 'prescription', status: 2);
      fetchPharmacyOrders(tab: 'prescription', status: 3);
      fetchPharmacyOrders(tab: 'prescription', status: 4);
      fetchPharmacyOrders(tab: 'prescription', status: 9);
      fetchPharmacyOrders(status: 1);
      fetchPharmacyOrders(status: 2);
      fetchPharmacyOrders(status: 3);
      fetchPharmacyOrders(status: 4);
      fetchPharmacyOrders(status: 9);
      fetchPharmacyOrders(status: 10);
      fetchPharmacyHome();
    }
    update();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
