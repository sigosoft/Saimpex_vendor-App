import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/model/profile_model.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/generated/l10n.dart';

import '../utils/utils.dart';
import '../model/home_model.dart';
// import 'grocery_controller.dart';
// import 'cart_controller.dart';
// import 'chat_controller.dart';
import 'package:saimpex_vendor/controller/chat_controller.dart';
import 'profile_controller.dart';

class HomeController extends GetxController {
  final StreamController<void> _refreshStreamController = StreamController<void>.broadcast();
  Stream<void> get refreshStream => _refreshStreamController.stream;

  void triggerFullRefresh() {
    if (!_refreshStreamController.isClosed) {
      _refreshStreamController.add(null);
    }
  }
  int currentIndex = 0;
  int selectedcurrentIndex = 0;
  final FlutterLocalization localization = FlutterLocalization.instance;

  String selectedLocation = '';
  String userName = '';
  TextEditingController searchController = TextEditingController();

  String? targetOrderStatusTab;

  HomeModel? homeData;
  int? autoAcceptMode; // API mapping: 1 = ON, 2 = OFF
  bool isFirstLoadRunning = true;

  /// Set when the last home load failed (shown with Retry instead of
  /// "No orders found"); null after a successful load.
  String? homeError;
  bool isLoadMoreRunning = false;
  ScrollController scrollController = ScrollController();

  bool badge = false;
  int unreadChatCount = 0;
  int currentOrderStatus = 1;

  // Manual (2) is the server default; an unknown mode hid the Pending tab.
  bool get isAutoAcceptOrders => (autoAcceptMode ?? 2) == 1;

  @override
  void onInit() {
    initAsync();
    super.onInit();
  }

  Future<void> initAsync() async {
    scrollController = ScrollController()..addListener(_loadMore);
  }

  @override
  void dispose() {
    scrollController.dispose();
    _refreshStreamController.close();
    super.dispose();
  }

  Future<void> onTabTapped(int index, BuildContext context) async {
    selectedcurrentIndex = index;
    update();

    // Load corresponding API based on selected tab
    try {
      switch (index) {
        case 0: // Home tab
          await fetchHome(context, orderStatus: currentOrderStatus);
          break;
        case 1: // My Restaurant tab
          // Reload restaurant data if needed
          final ProfileController profileController =
              Get.find<ProfileController>();
          await profileController.getProfile(context);
          await profileController.getRatingsReviews(context);
          break;
        case 2: // Chat tab
          // Clear badge immediately when user navigates to chat
          unreadChatCount = 0;
          update();
          // Reload chat data if needed
          final ChatController chatController = Get.put(ChatController());
          await chatController.getAllConversations(context);
          // Refresh count after viewing
          fetchUnreadChatCount();
          break;
        case 3: // Settings tab
          // Reload settings/profile data if needed
          break;
      }
    } catch (e) {
      debugPrint("Error loading data for tab $index: $e");
    }
  }

  Future<void> fetchNotificationCount() async {
    var token = await getSavedObject("token");
    dynamic count = await getSavedObject("noti_count");
    if (count != null) {
      if (count == "1") {
        badge = true;
      } else {
        badge = false;
      }
    } else {
      badge = false;
    }
    if (token.toString() == "null" || token.toString() == "") {
      userName = "Guest";
      var address = await getSavedObject("address");
      selectedLocation = address?.toString() ?? "";
    } else {
      var name = await getSavedObject("name");
      userName = name?.toString() ?? "";
      var address = await getSavedObject("address");
      selectedLocation = address?.toString() ?? "";
    }
    update();
  }

  /// Next page of the order list until the server's last_page (it was a
  /// mock that stopped after the first page).
  void _loadMore() async {
    final orders = homeData?.data?.orders;
    final current = orders?.currentPage ?? 1;
    final last = orders?.lastPage ?? 1;
    final context = Get.context;
    if (current >= last ||
        isFirstLoadRunning ||
        isLoadMoreRunning ||
        context == null ||
        scrollController.position.extentAfter >= 300) {
      return;
    }
    await fetchHome(
      context,
      orderStatus: currentOrderStatus,
      keyword: searchController.text.trim(),
      page: current + 1,
      isLoadMore: true,
    );
  }

  Future<void> fetchHome(
    BuildContext context, {
    required int orderStatus,
    String keyword = "",
    int limit = 5,
    int page = 1,
    bool isLoadMore = false,
    bool quiet = false,
  }) async {
    currentOrderStatus = orderStatus;
    try {
      if (!isLoadMore) {
        // A quiet reload (poll, push, after an action) keeps the list on
        // screen: the loader replaced it and the list jumped to the top (VA-07).
        if (!quiet) {
          isFirstLoadRunning = true;
          update();
        }
      } else {
        isLoadMoreRunning = true;
        update();
      }
      var token = await getSavedObject("token");
      if (token != null) {
        DioClient().updateToken(token);
      } else {
        DioClient().updateToken("");
      }

      Map<String, dynamic> queryParams = {
        "order_status": orderStatus,
        "keyword": keyword,
        "limit": limit,
      };
      if (page > 1) {
        queryParams["page"] = page;
      }

      final response = await DioClient().get(
        ApiEndPoints.home,
        query: queryParams,
      );

      if (response.data != null &&
          response.data['status']?.toString() == "true") {
        if (!isLoadMore) homeError = null;
        HomeModel newHomeModel = HomeModel.fromJson(
          response.data as Map<String, dynamic>?,
        );

        if (isLoadMore && homeData?.data != null) {
          if (newHomeModel.data?.orders?.data != null &&
              homeData!.data!.orders != null) {
            List<OrderData> existingOrders = List.from(
              homeData!.data!.orders!.data ?? [],
            );
            existingOrders.addAll(newHomeModel.data!.orders!.data!);

            Orders updatedOrders = Orders(
              currentPage: newHomeModel.data!.orders!.currentPage,
              lastPage: newHomeModel.data!.orders!.lastPage,
              total: newHomeModel.data!.orders!.total,
              data: existingOrders,
            );

            HomeData updatedData = HomeData(
              membership: homeData!.data!.membership,
              summary: homeData!.data!.summary,
              vendor: homeData!.data!.vendor,
              orders: updatedOrders,
            );

            homeData = HomeModel(
              status: homeData!.status,
              message: homeData!.message,
              data: updatedData,
            );
          }
        } else {
          homeData = newHomeModel;
        }
      } else if (!isLoadMore) {
        homeError = serverMessage(response.data) ?? S.current.errorLoadFailed;
      }
      debugPrint("home model: ${response.data}");
    } catch (error) {
      debugPrint("home Error: $error");
      if (!isLoadMore) homeError = friendlyError(error);
      fetchUnreadChatCount();
    } finally {
      if (!isLoadMore) {
        isFirstLoadRunning = false;
      } else {
        isLoadMoreRunning = false;
      }
      fetchUnreadChatCount();
      update();
    }
  }

  Future<void> refreshHomeData(BuildContext context) async {
    await fetchHome(
      context,
      orderStatus: currentOrderStatus,
      keyword: searchController.text.trim(),
      quiet: true,
    );
  }

  /// Pending (status 1) orders straight from the server, without touching the
  /// list on screen. The home polls this so a new order shows up even when
  /// its push never arrives (VA-01). Returns null when the call fails.
  Future<List<OrderData>?> fetchPendingOrders({int limit = 10}) async {
    try {
      final token = await getSavedObject("token");
      if (token == null || token.toString().isEmpty) return null;
      DioClient().updateToken(token);
      final response = await DioClient().get(
        ApiEndPoints.home,
        query: {"order_status": 1, "keyword": "", "limit": limit},
      );
      if (response.data == null ||
          response.data['status']?.toString() != "true") {
        return null;
      }
      final model = HomeModel.fromJson(response.data as Map<String, dynamic>?);
      return model.data?.orders?.data ?? <OrderData>[];
    } catch (error) {
      debugPrint("fetchPendingOrders error: $error");
      return null;
    }
  }

  Future<void> fetchUnreadChatCount() async {
    try {
      var token = await getSavedObject("token");
      if (token == null ||
          token.toString().isEmpty ||
          token.toString() == "null")
        return;
      DioClient().updateToken(token);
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

  Future<void> updateAutoAcceptOrders(BuildContext context, int status) async {
    try {
      showLoadingDialog(context);
      final prev = autoAcceptMode;
      autoAcceptMode = status;
      update();
      var token = await getSavedObject("token");
      if (token != null) {
        DioClient().updateToken(token);
      } else {
        DioClient().updateToken("");
      }
      var formData = {"auto_accept_mode": status};
      final response = await DioClient().post(
        ApiEndPoints.updateAutoAcceptOrders,
        body: formData,
      );
      if (context.mounted) {
        Get.back();
      }
      if (response.data['status'] == 'true' ||
          response.data['status'] == true) {
        if (context.mounted) {
          String successMessage = "Auto accept orders updated successfully";
          final msg = response.data['message'];
          if (msg is String && msg.trim().isNotEmpty) {
            successMessage = msg.trim();
          } else if (msg is Map &&
              msg.containsKey('message_en') &&
              msg['message_en'] is List &&
              (msg['message_en'] as List).isNotEmpty) {
            successMessage = (msg['message_en'] as List).first.toString();
          }
          showToast(context, successMessage);
        }
      } else {
        autoAcceptMode = prev;
        update();
        if (context.mounted) {
          showToast(
            context,
            serverMessage(response.data) ??
                S.current.somethingWentWrong,
          );
        }
      }
    } catch (error) {
      // best-effort rollback if request fails
      // (keep current value if we never changed it)
      update();
      if (context.mounted) {
        Get.back();
        showToast(context, friendlyError(error));
      }
    }
  }

  Future<void> getProfile(
    BuildContext context, {
    int page = 1,
    int limit = 10,
    bool isLoadMore = false,
  }) async {
    try {
      update();
      var token = await getSavedObject("token");
      if (token != null) {
        DioClient().updateToken(token);
      } else {
        DioClient().updateToken("");
      }
      var vendorType = await getSavedObject("vendorType");
      final response = await DioClient().get(
        ApiEndPoints.profile,
        query: {"vendor_type": vendorType ?? "1", "limit": limit, "page": page},
      );
      ProfileModel profileModel = ProfileModel.fromJson(response.data);
      if (profileModel.status == true) {
        autoAcceptMode = profileModel.data?.autoAcceptMode ?? autoAcceptMode;
        debugPrint("auto accept mode: ${profileModel.data?.autoAcceptMode}");
      }
    } catch (error) {
      debugPrint("getProfile Error: $error");
    } finally {
      update();
    }
  }
}
