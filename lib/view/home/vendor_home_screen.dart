import 'package:saimpex_vendor/utils/accept_deadline.dart';
import 'dart:async';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:saimpex_vendor/utils/vendor_words.dart';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:saimpex_vendor/controller/home_controller.dart';
import 'package:saimpex_vendor/controller/preorders_controller.dart';
import 'package:saimpex_vendor/view/home/preorders_screen.dart';
import 'package:saimpex_vendor/view/home/widgets/preorder_badge.dart';
import 'package:saimpex_vendor/controller/vendor_home_controller.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/model/home_model.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/utils/widgets/common_background.dart';
import 'package:saimpex_vendor/utils/widgets/custom_search_box.dart';
import 'package:saimpex_vendor/utils/widgets/no_data_widget.dart';
import 'package:saimpex_vendor/view/home/orders_view_all.dart';
import 'package:saimpex_vendor/view/home/widgets/vendor_dashboard_button.dart';
import 'package:saimpex_vendor/view/home/widgets/vendor_home_top_bar.dart';
import 'package:saimpex_vendor/view/home/widgets/vendor_membership_card.dart';
import 'package:saimpex_vendor/view/home/widgets/vendor_order_list_item.dart';
import 'package:saimpex_vendor/view/home/widgets/vendor_orders_header.dart';
import 'package:saimpex_vendor/view/home/widgets/vendor_stats_section.dart';
import 'package:saimpex_vendor/view/home/widgets/vendor_status_tabs.dart';
import 'package:saimpex_vendor/controller/order_details_controller.dart';
import 'package:saimpex_vendor/utils/printing/order_print_service.dart';
import 'package:saimpex_vendor/view/home/widgets/vendor_reject_order_sheet.dart';
import 'package:saimpex_vendor/view/notifications/notification.dart';

import '../../utils/utils.dart';
import '../../configs/ApiConfigs.dart';
import '../../configs/Dioclient.dart';
import '../../model/settings_model.dart';
import '../settings/maintenance.dart';
import '../settings/need_an_update.dart';
import 'package:saimpex_vendor/utils/widgets/error_retry_view.dart';

class VendorHomeScreen extends StatefulWidget {
  const VendorHomeScreen({super.key});

  @override
  State<VendorHomeScreen> createState() => _VendorHomeScreenState();
}

class _VendorHomeScreenState extends State<VendorHomeScreen>
    with WidgetsBindingObserver {
  final VendorHomeController vendorHomeController =
      const VendorHomeController();
  final HomeController homeController = Get.find<HomeController>();
  final PreordersController preordersController =
      Get.isRegistered<PreordersController>()
      ? Get.find<PreordersController>()
      : Get.put(PreordersController());
  final OrderDetailsController detailsController = Get.put(
    OrderDetailsController(),
  );
  String selectedTab = "Pending";
  StreamSubscription? _refreshSubscription;
  static const int _defaultLimit = 5;
  final Map<String, int> _tabCounts = {
    "Pending": 0,
    "Accepted": 0,
    "Preparing": 0,
    "Ready": 0,
    "On Going": 0,
    "Delivered": 0,
    "Cancelled": 0,
  };
  final List<String> tabs = [
    "Pending",
    "Accepted",
    "Preparing",
    "Ready",
    "On Going",
    "Delivered",
    "Cancelled",
  ];

  String _currentLanguageCode(BuildContext context) {
    return (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en')
        .toLowerCase();
  }

  String _resolveMembershipName(BuildContext context, Membership? membership) {
    final langCode = _currentLanguageCode(context);
    final nameEn = membership?.nameEn?.trim() ?? '';
    final nameFr = membership?.nameFr?.trim() ?? '';
    final nameAr = membership?.nameAr?.trim() ?? '';

    String resolved;
    switch (langCode) {
      case 'ar':
        resolved = nameAr.isNotEmpty
            ? nameAr
            : (nameEn.isNotEmpty ? nameEn : nameFr);
        break;
      case 'fr':
        resolved = nameFr.isNotEmpty
            ? nameFr
            : (nameEn.isNotEmpty ? nameEn : nameAr);
        break;
      default:
        resolved = nameEn.isNotEmpty
            ? nameEn
            : (nameFr.isNotEmpty ? nameFr : nameAr);
    }

    if (resolved.trim().isEmpty) return S.of(context).membership;

    // Backend sometimes returns French words even for English names.
    // Only normalize "offre -> offer" when UI language is English.
    return langCode == 'en'
        ? translateOffreToEnglish(resolved, 'en')
        : resolved;
  }

  @override
  void initState() {
    super.initState();
    if (homeController.targetOrderStatusTab != null) {
      selectedTab = homeController.targetOrderStatusTab!;
      homeController.targetOrderStatusTab = null;
    }
    _refreshSubscription = homeController.refreshStream.listen((_) {
      if (mounted) {
        _fetchOrders(quiet: true);
      }
    });
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // final homeController = Get.put(HomeController());
      maintenance(context);
    });
    _startPolling();
    // Record the orders already there now, not after [_pollEvery]: an order
    // that came in before the first look was taken as an old one and never
    // opened the "New order!" popup (phone test, 1 Jan 2027).
    _pollNewOrders();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshSubscription?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint("=== App resumed, auto-refreshing orders ===");
      _startPolling();
      _fetchOrders(quiet: true);
      _pollNewOrders();
    } else if (state == AppLifecycleState.paused) {
      _pollTimer?.cancel();
    }
  }

  // New orders without a push (VA-01): the restaurant home only refreshed on
  // a push, so an order whose push never arrived stayed hidden until the app
  // was restarted. While the app is open, look for new pending orders every
  // [_pollEvery]; a new one rings the same popup as a push and reloads the list.
  static const Duration _pollEvery = Duration(seconds: 30);
  Timer? _pollTimer;
  bool _polling = false;
  bool _pollPrimed = false;

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(_pollEvery, (_) => _pollNewOrders());
  }

  Future<void> _pollNewOrders() async {
    if (!mounted || _polling) return;
    _polling = true;
    try {
      final pending = await homeController.fetchPendingOrders();
      if (!mounted || pending == null) return;
      final ids = pending
          .map((o) => o.id?.toString() ?? '')
          .where((id) => id.isNotEmpty)
          .toList();
      // The first look only records what is already there.
      if (!_pollPrimed) {
        _pollPrimed = true;
        FCM.alertedOrderIds.addAll(ids);
        return;
      }
      final fresh = pending
          .where((o) => !FCM.alertedOrderIds.contains(o.id?.toString() ?? ''))
          .where((o) => (o.id?.toString() ?? '').isNotEmpty)
          .toList();
      if (fresh.isEmpty) {
        // No new order, but statuses may have moved elsewhere (kitchen
        // Prepare / Ready, driver, cancel): reload the list and the tab
        // counts too, in case the live Pusher event was missed.
        await _fetchOrders(quiet: true);
        return;
      }
      for (final o in fresh) {
        FCM.showInAppNewOrderAlert({
          'type': 'new_order_request',
          'order_id': o.id.toString(),
          if ((o.orderCode ?? '').isNotEmpty) 'order_code': o.orderCode!,
          if ((o.total?.toString() ?? '').isNotEmpty)
            'total_delivery_amount': o.total.toString(),
        });
      }
      await _fetchOrders(quiet: true);
    } finally {
      _polling = false;
    }
  }

  Future<void> maintenance(BuildContext context) async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String buildNumber = packageInfo.version;
      final response = await DioClient().get(ApiEndPoints.vendorappSettings);
      if (!mounted) return;
      SettingsModel model = SettingsModel.fromJson(response.data);
      debugPrint("settings model: ${response.data}");
      debugPrint("current version vendor: $buildNumber");
      if (model.status.toString() == "true") {
        if (Platform.isAndroid &&
            model.data?.settings?[0].maintenanceAndroidVendor.toString() ==
                "1") {
          Get.offAll(
            Maintenance(
              serverDownReason: model
                  .data
                  ?.settings?[0]
                  .maintenanceReasonAndroidVendor
                  .toString(),
            ),
          );
        } else if (Platform.isIOS &&
            model.data?.settings?[0].maintenanceIosVendor.toString() == "1") {
          Get.offAll(
            Maintenance(
              serverDownReason: model
                  .data
                  ?.settings?[0]
                  .maintenanceReasonIosVendor
                  .toString(),
            ),
          );
        } else if (Platform.isAndroid &&
            (model.data?.settings?[0].playStoreUpdateVendor.toString() == "1" &&
                versionToCode(
                      model.data?.settings?[0].playStoreVersionVendor
                              .toString() ??
                          "",
                    ) >
                    versionToCode(buildNumber.toString()))) {
          Get.offAll(() => NeedAnUpdate());
        } else if (Platform.isIOS &&
            (model.data?.settings?[0].appStoreUpdateVendor.toString() == "1" &&
                versionToCode(
                      model.data?.settings?[0].appStoreVersionVendor
                              .toString() ??
                          "",
                    ) >
                    versionToCode(buildNumber.toString()))) {
          Get.offAll(() => NeedAnUpdate());
        } else {
          if (mounted) {
            _fetchOrders();
          }
        }
      } else {
        if (mounted) {
          _fetchOrders();
        }
      }
    } catch (error, stackTrace) {
      debugPrint("maintenance Error: $error");
      debugPrint("maintenance StackTrace: $stackTrace");
      if (mounted) {
        _fetchOrders();
      }
    }
  }

  int _statusValue(String tab) {
    switch (tab) {
      case "Pending":
        return 1;
      case "Accepted":
        return 2;
      case "Preparing":
        return 3;
      case "Ready":
        return 4;
      case "On Going":
        return 8;
      case "Delivered":
        return 9;
      case "Cancelled":
        return 10;
      default:
        return 1;
    }
  }

  /// Entry to the pre-orders list: count and the next delivery time.
  Widget _preordersTile() {
    final next = preordersController.preorders.first;
    return GestureDetector(
      onTap: () async {
        await Get.to(() => const PreordersScreen());
        if (mounted) setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: preorderTint,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.event_note, color: preorderColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S
                        .of(context)
                        .upcomingPreordersCount(
                          '${preordersController.preorders.length}',
                        ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${S.of(context).orderIdLabel(next.orderCode)} · '
                    '${formatPreorderTime(next.scheduledFor)} · '
                    '${preorderDueText(next.scheduledFor)}',
                    style: const TextStyle(fontSize: 12, color: preorderColor),
                  ),
                ],
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left
                  : Icons.chevron_right,
              color: preorderColor,
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(int? status) {
    switch (status) {
      case 1:
        return S.current.pending;
      case 2:
        return S.current.accepted;
      case 3:
        return S.current.preparing;
      case 4:
        return S.current.ready;
      case 5:
        return S.current.assignedStatus;
      case 6:
        return reachedVendorLabel();
      case 7:
        return S.of(context).pickedUp;
      case 8:
        return S.of(context).delivering;
      case 9:
        return S.current.delivered;
      case 10:
        return S.current.cancelled;
      default:
        return S.current.pending;
    }
  }

  Future<void> _fetchOrders({String? keyword, bool quiet = false}) async {
    await homeController.getProfile(context);
    if (!mounted) return;

    // Switch away from Pending tab if auto-accept is enabled
    if (homeController.isAutoAcceptOrders && selectedTab == "Pending") {
      setState(() {
        selectedTab = "Accepted";
      });
    }

    // Pre-order badges come from GET preorders (home orders carry no scheduled_for).
    preordersController.fetch().then((_) {
      if (mounted) setState(() {});
    });

    await homeController.fetchHome(
      context,
      orderStatus: _statusValue(selectedTab),
      keyword: keyword ?? homeController.searchController.text.trim(),
      limit: _defaultLimit,
      quiet: quiet,
    );
    if (!mounted) return;
    _refreshSelectedTabCount();
  }

  /// Every tab badge from the server's per-status counts. Only the open
  /// tab's badge was ever updated, so after an action the others kept an old
  /// number ("Pending 01" with no pending order, VA-06 / VA-16).
  void _refreshSelectedTabCount() {
    if (!mounted) return;
    final orders = homeController.homeData?.data?.orders;
    final summary = homeController.homeData?.data?.summary;
    final searching = homeController.searchController.text.trim().isNotEmpty;
    setState(() {
      if (summary != null) {
        _tabCounts["Pending"] = summary.pendingOrdersCount ?? 0;
        _tabCounts["Accepted"] = summary.acceptedOrdersCount ?? 0;
        _tabCounts["Preparing"] = summary.processedOrdersCount ?? 0;
        _tabCounts["Ready"] = summary.readyOrdersCount ?? 0;
        _tabCounts["On Going"] = summary.ongoingOrdersCount ?? 0;
        _tabCounts["Delivered"] = summary.completedOrdersCount ?? 0;
        _tabCounts["Cancelled"] = summary.cancelledOrdersCount ?? 0;
      }
      // While searching, the open tab shows how many orders match.
      if (summary == null || searching) {
        _tabCounts[selectedTab] = orders?.total ?? orders?.data?.length ?? 0;
      }
    });
  }

  void _handleAcceptOrder(String orderId, {bool print = false}) {
    // Coming back to the home focused the search box again and opened the
    // keyboard after every action (VA-07).
    FocusManager.instance.primaryFocus?.unfocus();
    // Accept & Print didn't pass printAfter, so nothing printed. The tab
    // count drops at the tap and comes back if the server refuses (V-B5).
    Future<void> accept({required bool print}) async {
      final tab = selectedTab;
      setState(() {
        final n = (_tabCounts[tab] ?? 0) - 1;
        _tabCounts[tab] = n < 0 ? 0 : n;
      });
      final vendorType =
          homeController.homeData?.data?.vendor?.vendorType?.toString() ?? "0";
      final ok = vendorType == "1"
          ? await detailsController.acceptRestaurantOrder(
              context,
              orderId,
              printAfter: print,
            )
          : await detailsController.acceptGroceryOrder(
              context,
              orderId,
              printAfter: print,
            );
      if (!mounted) return;
      if (!ok) {
        setState(() => _tabCounts[tab] = (_tabCounts[tab] ?? 0) + 1);
        return;
      }
      // Re-read the list and every tab badge from the server once it has
      // accepted: "Pending 01" stayed until another tab was tapped (phone
      // check 7 Nov, ORD-001546).
      await _fetchOrders(quiet: true);
    }

    // The card has its own Accept & Print, so Accept no longer opens a
    // second Accept / Accept & Print / Cancel dialog (VA-04).
    accept(print: print);
  }

  Future<void> _handleCancelOrder(String orderId) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final vendorType =
        homeController.homeData?.data?.vendor?.vendorType?.toString() ?? "0";
    final isRestaurant = vendorType == "1";
    final selectedReason = await showVendorRejectOrderSheet(
      context,
      isRestaurant: isRestaurant,
    );
    if (selectedReason != null && mounted) {
      if (isRestaurant) {
        detailsController.cancelRestaurantOrder(
          context,
          orderId,
          reason: selectedReason,
        );
      } else {
        detailsController.cancelGroceryOrder(
          context,
          orderId,
          reason: selectedReason,
        );
      }
    }
  }

  void _handleMarkAsReady(String orderId) {
    FocusManager.instance.primaryFocus?.unfocus();
    final vendorType =
        homeController.homeData?.data?.vendor?.vendorType?.toString() ?? "0";
    if (vendorType == "1") {
      detailsController.markAsReadyRestaurantOrder(context, orderId);
    } else {
      detailsController.markAsReadyGroceryOrder(context, orderId);
    }
  }

  void _handleMarkSelfPickupCompleted(String orderId) {
    detailsController.markSelfPickupCompleted(context, orderId);
  }

  Future<void> _handlePrintOrder(String orderId) async {
    try {
      await OrderPrintService().printOrder(orderId: orderId);
      if (!mounted) return;
      showToast(context, S.of(context).rsPrintedSuccessfully);
    } catch (error) {
      // No printer, no Bluetooth permission… : one clear message (it showed
      // the raw "PlatformException(…)" text, test report 1 Dec 2026).
      debugPrint('Print error: $error');
      if (!mounted) return;
      showToast(context, printErrorText(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;
    final layout = vendorHomeController.getLayoutConfig(
      screenWidth: size.width,
      screenHeight: size.height,
      topPadding: mediaQuery.padding.top,
    );
    return GetBuilder<HomeController>(
      builder: (controller) {
        dynamic userName = controller.homeData?.data?.vendor?.nameEn;
        final membership = controller.homeData?.data?.membership;
        final summary = controller.homeData?.data?.summary;
        final List<OrderData> orders =
            controller.homeData?.data?.orders?.data ?? <OrderData>[];
        final membershipName = _resolveMembershipName(context, membership);
        // No chip until the membership arrives (it showed a red
        // "Expires in 0 days" while the home screen was loading).
        final expiryText = membership?.daysLeft == null
            ? ''
            : S.of(context).expiresInDays('${membership!.daysLeft}');
        return CommonBackground(
          resizeToAvoidBottomInset: false,
          child: SizedBox.expand(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: layout.topOffset),
                VendorHomeTopBar(
                  horizontalPadding: layout.horizontalPadding,
                  userName: userName,
                ),
                // Only the top bar stays fixed. The membership card and the
                // stats used to be fixed too and took about half of a phone
                // screen, leaving little room for the orders (test report,
                // 1 Dec 2026); they now scroll away with the list.
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await _fetchOrders();
                    },
                    color: colorPrimary,
                    // The search box and status tabs stay pinned under the
                    // top bar while the list scrolls; they scrolled away
                    // with it (BUG-072, 1 Dec 2026).
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              const SizedBox(height: 28),
                              VendorMembershipCard(
                                horizontalPadding: layout.horizontalPadding,
                                width: size.width,
                                height: layout.membershipCardHeight,
                                membershipName: membershipName,
                                expiryText: expiryText,
                                isWarning:
                                    (membership?.expiresInDays ?? 0) <= 10,
                              ),
                              const SizedBox(height: 24),
                              VendorStatsSection(
                                horizontalPadding: layout.horizontalPadding,
                                todayOrders: (summary?.todayOrders ?? 0)
                                    .toString(),
                                totalOrders: (summary?.totalOrders ?? 0)
                                    .toString(),
                                totalProducts: (summary?.totalProducts ?? 0)
                                    .toString(),
                              ),
                              const SizedBox(height: 24),
                              VendorDashboardButton(
                                horizontalPadding: layout.horizontalPadding,
                                width: size.width,
                                height: layout.dashboardButtonHeight,
                              ),
                              const SizedBox(height: 16),
                              // The large Auto-Accept card is gone from the home
                              // (its switch is now in Settings > Business
                              // settings). While it is on, one slim line says so,
                              // because it hides the Pending tab.
                              if (controller.isAutoAcceptOrders) ...[
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: layout.horizontalPadding,
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        color: Color(0xFF16A34A),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          S
                                              .of(context)
                                              .autoAcceptOrdersSubtitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF4B5563),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                              ],
                              if (preordersController.preorders.isNotEmpty)
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    layout.horizontalPadding,
                                    0,
                                    layout.horizontalPadding,
                                    10,
                                  ),
                                  child: _preordersTile(),
                                ),
                              VendorOrdersHeader(
                                horizontalPadding: layout.horizontalPadding,
                              ),
                              const SizedBox(height: 5),
                            ],
                          ),
                        ),
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: _PinnedOrdersBar(
                            height: 44 + 16 + layout.tabsHeight + 16,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: layout.horizontalPadding,
                                  ),
                                  child: CustomSearchBox(
                                    hintText: S.of(context).searchByIdName,
                                    controller: controller.searchController,
                                    onChanged: (value) async {
                                      await controller.fetchHome(
                                        context,
                                        orderStatus: _statusValue(selectedTab),
                                        keyword: value.trim(),
                                        limit: _defaultLimit,
                                      );
                                      _refreshSelectedTabCount();
                                    },
                                    boxColor: Colors.white,
                                    showSearchIcon: true,
                                    width: layout.searchBoxWidth,
                                    height: 44,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                VendorStatusTabs(
                                  height: layout.tabsHeight,
                                  leftPadding: layout.horizontalPadding,
                                  tabWidth: layout.tabWidth,
                                  tabs: controller.isAutoAcceptOrders
                                      ? tabs
                                            .where((t) => t != "Pending")
                                            .toList()
                                      : tabs,
                                  tabCounts: _tabCounts,
                                  selectedTab: selectedTab,
                                  onTabChanged: (tab) {
                                    setState(() {
                                      selectedTab = tab;
                                    });
                                    _fetchOrders();
                                  },
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              controller.isFirstLoadRunning
                                  ? LoadingTimeout(onRetry: _fetchOrders)
                                  : orders.isEmpty &&
                                        controller.homeError != null
                                  ? ErrorRetryView(
                                      message: controller.homeError,
                                      onRetry: _fetchOrders,
                                    )
                                  : orders.isEmpty
                                  ? NoDataWidget(
                                      context,
                                      S.of(context).noOrdersFound,
                                      "",
                                      "lib/assets/images/nodata.png",
                                    )
                                  : ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      padding: const EdgeInsets.only(
                                        top: 8,
                                        bottom: 20,
                                      ),
                                      itemCount: orders.length > 5
                                          ? 5
                                          : orders.length,
                                      itemBuilder: (context, index) {
                                        final order = orders[index];
                                        final price =
                                            double.tryParse(
                                              order.total ?? "0",
                                            ) ??
                                            0;
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 16,
                                          ),
                                          child: VendorOrderListItem(
                                            horizontalPadding:
                                                layout.horizontalPadding,
                                            orderId:
                                                order.id?.toString() ?? "NA",
                                            orderCode: order.orderCode,
                                            customerName:
                                                order.userName ??
                                                S.of(context).unknown,
                                            itemsCount:
                                                order.orderItemsCount ?? 0,
                                            price: price,
                                            // Ready tab: when the order became Ready (ready_at, backend #223),
                                            // like vendor web; the placed time until the API sends it.
                                            dateTime: selectedTab == "Ready" && order.displayReadyAt != null
                                                ? order.displayReadyAt!
                                                : order.displayPlacedAt,
                                            dateLabel: selectedTab == "Ready" && order.displayReadyAt != null
                                                ? S.of(context).readyAtLabel
                                                : null,
                                            status: _statusLabel(order.status),
                                            deliveryBoyName:
                                                order.deliveryBoyName,
                                            cancelReason: order.cancelReason,
                                            type: order.type,
                                            deliveryType: order.deliveryType,
                                            isSelfPickup: order.isSelfPickup,
                                            acceptBy: order.status == 1 &&
                                                    preordersController.forOrder(
                                                          order.id?.toString(),
                                                        ) ==
                                                        null
                                                ? AcceptDeadline.deadlineFor(order.placedAt)
                                                : null,
                                            scheduledFor: preordersController
                                                .forOrder(order.id?.toString())
                                                ?.scheduledFor,
                                            onMarkSelfPickupCompleted: () =>
                                                _handleMarkSelfPickupCompleted(
                                                  order.id?.toString() ?? "",
                                                ),
                                            onAccept: () => _handleAcceptOrder(
                                              order.id?.toString() ?? "",
                                            ),
                                            onAcceptAndPrint: () =>
                                                _handleAcceptOrder(
                                                  order.id?.toString() ?? "",
                                                  print: true,
                                                ),
                                            onReject: () => _handleCancelOrder(
                                              order.id?.toString() ?? "",
                                            ),
                                            onMarkAsReady: () =>
                                                _handleMarkAsReady(
                                                  order.id?.toString() ?? "",
                                                ),
                                            onPrint: () => _handlePrintOrder(order.id?.toString() ?? ""),
                                          ),
                                        );
                                      },
                                    ),
                              // "View All" at the end of the list, on the right
                              // (owner, 3 Dec 2026); it was next to ORDERS.
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: layout.horizontalPadding,
                                  ),
                                  child: TextButton(
                                    onPressed: () =>
                                        Get.to(() => const OrdersViewAll()),
                                    child: Text(
                                      S.of(context).viewAll,
                                      style: appFont('Rubik',
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFFF5216),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 100),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Search box + status tabs, pinned under the top bar while the orders
/// scroll (BUG-072). Same background as the page, with a thin shadow once
/// the list runs under it.
class _PinnedOrdersBar extends SliverPersistentHeaderDelegate {
  _PinnedOrdersBar({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: height,
      alignment: Alignment.topCenter,
      decoration: BoxDecoration(
        color: const Color(0xFFFDFDFD),
        boxShadow: overlapsContent
            ? const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedOrdersBar oldDelegate) => true;
}
