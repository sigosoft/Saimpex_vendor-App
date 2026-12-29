import 'package:saimpex_vendor/utils/widgets/customer_avatar.dart';
import 'package:saimpex_vendor/water/core/water_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/water/controller/home_controller.dart';
import 'package:saimpex_vendor/water/core/constants/app_assets.dart';
import 'package:saimpex_vendor/water/core/constants/app_colors.dart';
import 'package:saimpex_vendor/water/model/home_order.dart';
import 'package:saimpex_vendor/water/view/account/account_view.dart';
import 'package:saimpex_vendor/water/view/chat/chat_view.dart';
import 'package:saimpex_vendor/water/view/chat/messages_list_view.dart';
import 'package:saimpex_vendor/water/view/home/pause_subscription_sheet.dart';
import 'package:saimpex_vendor/water/view/home/reject_order_sheet.dart';
import 'package:saimpex_vendor/water/view/inventory/inventory_view.dart';
import 'package:saimpex_vendor/water/view/notifications/notifications_view.dart';
import 'package:saimpex_vendor/water/view/order_details/order_details_view.dart';
import 'package:saimpex_vendor/water/view/subscription_calendar/subscription_calendar_view.dart';
import 'package:saimpex_vendor/water/view/subscription_details/subscription_details_view.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/bidi_text.dart';
import 'package:saimpex_vendor/utils/widgets/error_retry_view.dart';
import 'package:saimpex_vendor/view/home/widgets/vendor_membership_card.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  WaterHomeController get controller => Get.find<WaterHomeController>();

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<WaterHomeController>()) {
      Get.put(WaterHomeController());
    } else {
      Get.find<WaterHomeController>().fetchHome();
      Get.find<WaterHomeController>().fetchUnreadChatCount();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<WaterHomeController>(
      builder: (_) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark.copyWith(
            statusBarColor: Colors.transparent,
          ),
          child: Scaffold(
            backgroundColor: AppColors.backgroundBottom,
            body: Column(
              children: [
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 360),
                    reverseDuration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeInOutCubic,
                    switchOutCurve: Curves.easeInOutCubic,
                    transitionBuilder: (child, animation) {
                      final curved = CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOutCubic,
                      );
                      final slide = Tween<Offset>(
                        begin: const Offset(0.04, 0),
                        end: Offset.zero,
                      ).animate(curved);
                      return FadeTransition(
                        opacity: curved,
                        child: SlideTransition(position: slide, child: child),
                      );
                    },
                    layoutBuilder: (currentChild, previousChildren) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          ...previousChildren,
                          if (currentChild != null) currentChild,
                        ],
                      );
                    },
                    child: KeyedSubtree(
                      key: ValueKey<int>(controller.bottomNavIndex),
                      child: switch (controller.bottomNavIndex) {
                        0 => _buildHomeTab(context),
                        1 => _buildOrdersTab(context),
                        2 => const MessagesListView(embedded: true),
                        3 => const InventoryView(embedded: true),
                        _ => const AccountView(embedded: true),
                      },
                    ),
                  ),
                ),
                _BottomNav(
                  selectedIndex: controller.bottomNavIndex,
                  onSelect: controller.onBottomNavSelect,
                  unreadChatCount: controller.unreadChatCount,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primaryOrange,
      onRefresh: () => controller.fetchHome(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: AppColors.languageChip,
            padding: EdgeInsets.only(
              top: MediaQuery.paddingOf(context).top + 8,
              left: 16,
              right: 16,
              bottom: 12,
            ),
            child: _Header(welcomeText: controller.welcomeText),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Figma Water "Home": membership card under the header.
                if (controller.membershipName != null) ...[
                  VendorMembershipCard(
                    horizontalPadding: 0,
                    width: double.infinity,
                    height: 56,
                    membershipName: controller.membershipName!,
                    // "Expires in 0 days" was shown when the API sent no
                    // expiry; then no chip.
                    expiryText: controller.membershipDaysLeft == null
                        ? ''
                        : S.of(context).expiresInDays(controller.membershipDaysLeft.toString()),
                    isWarning: (controller.membershipDaysLeft ?? 99) <= 10,
                  ),
                  const SizedBox(height: 12),
                ],
                _StoreStatusCard(
                  isOpen: controller.isStoreOpen,
                  timings: controller.storeTimings,
                  onToggle: controller.toggleStore,
                ),
                const SizedBox(height: 12),
                // Figma: Today's Orders / Today's Deliveries. Gas has no
                // delivery calendar, so its second card stays New Orders.
                _MetricsGrid(
                  firstCount: controller.todayOrdersCount,
                  firstLabel: S.of(context).todaysOrders,
                  secondCount: WaterApi.isGas
                      ? controller.newOrdersCount
                      : controller.todayDeliveriesCount,
                  secondLabel: WaterApi.isGas
                      ? S.of(context).waterNewOrders
                      : S.of(context).todaysDeliveries,
                  preparing: controller.preparingOrdersCount,
                  ready: controller.readyOrdersCount,
                ),
                const SizedBox(height: 16),
                _TotalsRow(
                  orders: controller.totalOrdersValue,
                  completed: controller.completedOrdersValue,
                  revenue: controller.revenueValue,
                ),
                const SizedBox(height: 18),
                _OrdersHeader(onSeeAll: () => controller.onBottomNavSelect(1)),
                const SizedBox(height: 12),
                if (!WaterApi.isGas)
                _OrderTypeTabs(
                  selectedIndex: controller.selectedTabIndex,
                  onSelect: controller.selectOrderType,
                  oneTimeBadge: controller.newOrdersCount != '0'
                      ? controller.newOrdersCount
                      : null,
                  subscriptionBadge: controller.subscriptionOrdersCount != '0'
                      ? controller.subscriptionOrdersCount
                      : null,
                ),
                const SizedBox(height: 14),
                _SearchBlock(controller: controller.searchController),
                const SizedBox(height: 12),
                _StatusFilters(
                  filters: controller.activeFilters,
                  selectedIndex: controller.selectedFilterIndex.clamp(
                    0,
                    controller.activeFilters.length - 1,
                  ),
                  onSelect: controller.selectFilter,
                  badgeLabel: _filterBadgeLabel,
                ),
                if (controller.isSubscriptionTab) ...[
                  const SizedBox(height: 10),
                  const Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: _SubscriptionCalendarLink(),
                  ),
                ],
                const SizedBox(height: 12),
                if (controller.isSubscriptionTab)
                  if (controller.filteredSubscriptionOrders.isEmpty)
                    _loadState() ??
                        _EmptyOrders(
                          message: S.of(context).waterNoSubscriptionOrdersHere,
                        )
                  else
                    for (final order
                        in controller.filteredSubscriptionOrders.take(3))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SubscriptionOrderCard(order: order),
                      )
                else if (controller.filteredOrders.isEmpty)
                  _loadState() ??
                      _EmptyOrders(message: S.of(context).waterNoOrdersHere)
                else
                  for (final order in controller.filteredOrders.take(3))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _OrderCard(order: order),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String get _filterBadgeLabel {
    final count = controller.isSubscriptionTab
        ? controller.filteredSubscriptionOrders.length
        : controller.filteredOrders.length;
    return count.toString().padLeft(2, '0');
  }

  /// In place of an empty order list: Retry when the home load failed, the
  /// loader (with a time limit) while it runs; null otherwise.
  Widget? _loadState() {
    if (controller.homeError != null) {
      return ErrorRetryView(
        message: controller.homeError,
        onRetry: () => controller.fetchHome(),
      );
    }
    if (controller.isLoading) {
      return LoadingTimeout(
        onRetry: () => controller.fetchHome(),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(
            child: CircularProgressIndicator(color: AppColors.primaryOrange),
          ),
        ),
      );
    }
    return null;
  }

  Widget _buildOrdersTab(BuildContext context) {
    final subscription = controller.isSubscriptionTab;
    final filters = controller.activeFilters;
    final filterIndex = controller.selectedFilterIndex.clamp(
      0,
      filters.length - 1,
    );
    final oneTime = controller.filteredOrders;
    final subscriptions = controller.filteredSubscriptionOrders;
    final count = subscription ? subscriptions.length : oneTime.length;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.backgroundTop,
            AppColors.backgroundMid,
            Color(0xFFF7F7F7),
          ],
          stops: [0, 0.18, 1],
        ),
      ),
      child: Column(
        children: [
          SizedBox(height: MediaQuery.paddingOf(context).top + 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 44,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Text(
                    S.of(context).orders,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: InkWell(
                      onTap: () => controller.onBottomNavSelect(0),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.orangeChipBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.chevron_left_rounded,
                          color: AppColors.primaryOrange,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                if (!WaterApi.isGas)
                _OrderTypeTabs(
                  selectedIndex: controller.selectedTabIndex,
                  onSelect: controller.selectOrderType,
                  oneTimeBadge: controller.newOrdersCount != '0'
                      ? controller.newOrdersCount
                      : null,
                  subscriptionBadge: controller.subscriptionOrdersCount != '0'
                      ? controller.subscriptionOrdersCount
                      : null,
                ),
                const SizedBox(height: 14),
                _SearchBlock(controller: controller.searchController),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: _StatusFilters(
              filters: filters,
              selectedIndex: filterIndex,
              onSelect: controller.selectFilter,
              badgeLabel: count.toString().padLeft(2, '0'),
            ),
          ),
          if (subscription)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _SubscriptionCalendarLink(),
              ),
            ),
          const SizedBox(height: 14),
          Expanded(
            child: subscription
                ? (subscriptions.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          child: _loadState() ?? _EmptyOrders(
                            message: S
                                .of(context)
                                .waterNoSubscriptionOrdersHere,
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          itemCount: subscriptions.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _SubscriptionOrderCard(
                              order: subscriptions[index],
                            );
                          },
                        ))
                : (oneTime.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          child: _loadState() ?? _EmptyOrders(
                            message: S.of(context).waterNoOrdersHere,
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          itemCount: oneTime.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            return _OrderCard(order: oneTime[index]);
                          },
                        )),
          ),
        ],
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders({required this.message, this.subMessage});

  final String message;
  final String? subMessage;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF0F0F0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'lib/assets/images/nodata.png',
            height: 120,
            width: 140,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(
              Icons.receipt_long_outlined,
              size: 40,
              color: AppColors.textHint,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subMessage ?? S.of(context).waterTryAnotherStatusFilter,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textHint,
              fontWeight: FontWeight.w400,
              fontSize: 12.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({this.welcomeText});

  final String? welcomeText;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipOval(
          child: Image.asset(
            AppAssets.homeTopIcon,
            width: 42,
            height: 42,
            fit: BoxFit.cover,
            cacheWidth: 84,
            errorBuilder: (_, _, _) => Container(
              width: 42,
              height: 42,
              color: AppColors.primaryOrange,
              child: const Icon(
                Icons.local_shipping_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            welcomeText?.isNotEmpty == true
                ? welcomeText!
                : S.of(context).welcomeToSaimpexVendor,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsView(),
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.paymentDivider,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }
}

class _StoreStatusCard extends StatelessWidget {
  const _StoreStatusCard({
    required this.isOpen,
    required this.onToggle,
    this.timings,
  });

  final bool isOpen;
  final ValueChanged<bool> onToggle;
  final String? timings;

  static const Color _iconGreen = AppColors.iconGreen;
  static const Color _iconBg = AppColors.iconGreenBg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Image.asset(
              AppAssets.shopOpenIcon,
              width: 24,
              height: 24,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(
                Icons.storefront_outlined,
                color: _iconGreen,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  isOpen
                      ? TextSpan(
                          children: [
                            TextSpan(
                              text: S.of(context).waterOpen,
                              style: const TextStyle(
                                color: _iconGreen,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            const TextSpan(
                              text: ' • ',
                              style: TextStyle(
                                color: _iconGreen,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            TextSpan(
                              text: S.of(context).waterAcceptingOrders,
                              style: const TextStyle(
                                color: _iconGreen,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                          ],
                        )
                      : TextSpan(
                          children: [
                            TextSpan(
                              text: S.of(context).waterClosed,
                              style: const TextStyle(
                                color: Color(0xFF1A1A1A),
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            TextSpan(
                              text: ' • ${S.of(context).waterNotAccepting}',
                              style: TextStyle(
                                color: AppColors.error,
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                          ],
                        ),
                ),
                if ((timings ?? '').isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  timings!,
                  style: const TextStyle(
                    color: Color(0xFF757575),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                ],
              ],
            ),
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              onToggle(!isOpen);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 52,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: isOpen
                    ? const Color(0xFFFF5216)
                    : const Color(0xFFBDBDBD),
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: isOpen
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({
    required this.firstCount,
    required this.firstLabel,
    required this.secondCount,
    required this.secondLabel,
    this.preparing = '0',
    this.ready = '0',
  });

  final String firstCount;
  final String firstLabel;
  final String secondCount;
  final String secondLabel;
  final String preparing;
  final String ready;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MetricCard(
                count: firstCount,
                label: firstLabel,
                badgeGradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFF8A3D), Color(0xFFFF5216)],
                ),
                countColor: Colors.white,
              ),
            ),
            // Gas has no subscriptions (#84): no subscription card.
            if (!WaterApi.isGas) ...[
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                count: secondCount,
                label: secondLabel,
                badgeColor: const Color(0xFFB2DFDB),
                countColor: const Color(0xFF00695C),
              ),
            ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MetricCard(
                count: preparing,
                label: S.of(context).preparing,
                badgeColor: const Color(0xFFFFB300),
                countColor: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MetricCard(
                count: ready,
                label: S.of(context).ready,
                badgeColor: const Color(0xFF43A047),
                countColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.count,
    required this.label,
    required this.countColor,
    this.badgeColor,
    this.badgeGradient,
  });

  final String count;
  final String label;
  final Color countColor;
  final Color? badgeColor;
  final Gradient? badgeGradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 118),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeGradient == null ? badgeColor : null,
              gradient: badgeGradient,
              shape: BoxShape.circle,
            ),
            child: Text(
              count,
              style: TextStyle(
                color: countColor,
                fontWeight: FontWeight.w600,
                fontSize: 16,
                height: 1,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF1A1A1A),
              fontSize: 14,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  const _TotalsRow({
    this.orders = '0',
    this.completed = '0',
    this.revenue = '0',
  });

  final String orders;
  final String completed;
  final String revenue;

  static const Color _labelColor = AppColors.homeLabel;
  static const Color _valueColor = AppColors.homeValue;
  static const Color _dividerColor = AppColors.homeDivider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: _TotalItem(title: S.of(context).ordersHeader, value: orders),
          ),
          const _Line(),
          Expanded(
            child: _TotalItem(title: S.of(context).completed, value: completed),
          ),
          const _Line(),
          Expanded(
            child: _TotalItem(
              title: S.of(context).waterRevenueHeader,
              value: revenue,
              suffix: 'MRU',
              // No trend in the API: the arrow was always up and green.
              showTrend: false,
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 42, color: _TotalsRow._dividerColor);
  }
}

class _TotalItem extends StatelessWidget {
  const _TotalItem({
    required this.title,
    required this.value,
    this.suffix,
    this.showTrend = false,
  });

  final String title;
  final String value;
  final String? suffix;
  final bool showTrend;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showTrend) ...[
              const Icon(Icons.trending_up, size: 14, color: Color(0xFF43A047)),
              const SizedBox(width: 3),
            ],
            Text(
              title,
              style: const TextStyle(
                color: _TotalsRow._labelColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: _TotalsRow._valueColor,
                fontSize: 28,
                fontWeight: FontWeight.w600,
                height: 1,
              ),
            ),
            if (suffix != null) ...[
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  suffix!,
                  style: const TextStyle(
                    color: _TotalsRow._labelColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    height: 1,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _OrdersHeader extends StatelessWidget {
  const _OrdersHeader({this.onSeeAll});

  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          S.of(context).ordersHeader,
          style: const TextStyle(
            color: Color(0xFF000000),
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.4,
          ),
        ),
        InkWell(
          onTap: onSeeAll,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              S.of(context).viewAll,
              style: const TextStyle(
                color: Color(0xFFFF5216),
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderTypeTabs extends StatelessWidget {
  const _OrderTypeTabs({
    required this.selectedIndex,
    required this.onSelect,
    this.oneTimeBadge,
    this.subscriptionBadge,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final String? oneTimeBadge;
  final String? subscriptionBadge;

  static List<String> get _labels => [
    S.current.waterOneTimeOrders,
    S.current.waterSubscriptionOrders,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      clipBehavior: Clip.none,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFFF5216), Color(0xFFFF8F3D), Color(0xFFFFC04D)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segment = constraints.maxWidth / _labels.length;
          return SizedBox(
            height: 40,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedPositionedDirectional(
                  duration: const Duration(milliseconds: 420),
                  curve: Curves.easeInOutCubic,
                  start: selectedIndex * segment,
                  top: 0,
                  bottom: 0,
                  width: segment,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(24)),
                    ),
                  ),
                ),
                Row(
                  children: List.generate(_labels.length, (index) {
                    final selected = selectedIndex == index;
                    final badge = index == 0 ? oneTimeBadge : subscriptionBadge;
                    return Expanded(
                      child: _Seg(
                        label: _labels[index],
                        selected: selected,
                        badge: badge,
                        onTap: () {
                          if (index == selectedIndex) return;
                          HapticFeedback.selectionClick();
                          onSelect(index);
                        },
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Seg extends StatelessWidget {
  const _Seg({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 360),
              curve: Curves.easeInOutCubic,
              style: TextStyle(
                color: selected ? const Color(0xFF1A1A1A) : Colors.white,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                fontSize: 13,
              ),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (badge != null && selected)
            PositionedDirectional(
              end: 2,
              top: -3,
              child: Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Color(0xFFE53935),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SubscriptionCalendarLink extends StatelessWidget {
  const _SubscriptionCalendarLink();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const SubscriptionCalendarView(),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.calendarPurple),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.calendar_month_outlined,
              size: 14,
              color: AppColors.calendarPurple,
            ),
            SizedBox(width: 4),
            Text(
              S.of(context).waterSubscriptionCalendar,
              style: TextStyle(
                color: AppColors.calendarPurple,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBlock extends StatelessWidget {
  const _SearchBlock({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(
          color: Color(0xFF333333),
          fontSize: 14,
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          hintText: S.of(context).searchByIdName,
          hintStyle: const TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: Color(0xFF8E9AAF),
            size: 22,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(color: Color(0xFFE6E8F0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(28),
            borderSide: const BorderSide(color: Color(0xFFD0D5E0)),
          ),
        ),
      ),
    );
  }
}

class _StatusFilters extends StatelessWidget {
  const _StatusFilters({
    required this.filters,
    required this.selectedIndex,
    required this.onSelect,
    this.badgeLabel = '02',
  });

  final List<String> filters;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final String badgeLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: const EdgeInsets.only(top: 4, right: 16),
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final selected = selectedIndex == index;
          // No badge at 0: it read "00" (test day V-B2).
          final showBadge =
              selected && index == 0 && int.tryParse(badgeLabel) != 0;

          return GestureDetector(
            onTap: () => onSelect(index),
            behavior: HitTestBehavior.opaque,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: selected
                        ? const LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Color(0xFFFF5216),
                              Color(0xFFFF9800),
                              Color(0xFFFFB300),
                            ],
                          )
                        : null,
                    color: selected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: selected
                        ? null
                        : Border.all(color: const Color(0xFFE0E0E0)),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: const Color(
                                0xFFFF5216,
                              ).withValues(alpha: 0.22),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    filters[index],
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF333333),
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                ),
                if (showBadge)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFFFB300),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 2,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Text(
                        badgeLabel,
                        style: const TextStyle(
                          color: Color(0xFFFF9800),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final HomeOrder order;

  // Matched to design screenshot
  static const Color _orange = AppColors.primaryOrange;
  static const Color _selfPickupBlue = AppColors.selfPickupBlue;
  static const Color _nameColor = AppColors.textDark;
  static const Color _metaGray = AppColors.textSecondary;
  static const Color _avatarBg = AppColors.avatarPinkAlt;
  static const Color _avatarLetter = AppColors.avatarText;
  static const Color _newBadge = AppColors.newBadge;
  static const Color _acceptedBadge = AppColors.activeGreen;
  static const Color _preparingBadge = AppColors.preparingOrange;
  static const Color _readyBadge = AppColors.activeGreen;
  static const Color _chipBg = AppColors.orangeChipBg;
  static const Color _chipBorder = AppColors.orangeChipBorder;
  static const Color _rejectBorder = AppColors.fieldBorder;
  static const Color _scheduledBg = AppColors.scheduledBg;
  static const Color _scheduledBlue = AppColors.scheduledBlue;
  static const Color _partnerBg = AppColors.partnerBg;
  static const Color _partnerPurple = AppColors.partnerPurple;

  (String, Color) get _statusBadge {
    return switch (order.status) {
      HomeOrderStatus.newOrder => (S.current.waterNewBadge, _newBadge),
      HomeOrderStatus.accepted => (
        S.current.accepted.toUpperCase(),
        _acceptedBadge,
      ),
      HomeOrderStatus.preparing => (
        S.current.preparing.toUpperCase(),
        _preparingBadge,
      ),
      HomeOrderStatus.ready => (S.current.ready.toUpperCase(), _readyBadge),
      HomeOrderStatus.delivered => (
        S.current.delivered.toUpperCase(),
        _readyBadge,
      ),
      HomeOrderStatus.cancelled => (
        S.current.cancelled.toUpperCase(),
        AppColors.cancelledGray,
      ),
    };
  }

  String? get _primaryActionLabel {
    return switch (order.status) {
      HomeOrderStatus.accepted => S.current.prepareOrder,
      HomeOrderStatus.preparing => S.current.markAsReady,
      HomeOrderStatus.ready when !order.isDelivery =>
        S.current.waterMarkAsPickedUp,
      _ => null,
    };
  }

  bool get _isNewOrder => order.status == HomeOrderStatus.newOrder;
  bool get _isReady => order.status == HomeOrderStatus.ready;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrderDetailsView(order: order),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomerAvatar(
                  image: customerPhotoOf(order.orderData?.rawJson),
                  size: 44,
                  background: _avatarBg,
                  letter: Text(
                    order.customerName[0].toUpperCase(),
                    style: const TextStyle(
                      color: _avatarLetter,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.customerName,
                        style: const TextStyle(
                          color: _nameColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Figma: express orders show a yellow
                            // "Express Delivery" tag in place of "Delivery".
                            if (order.isExpress)
                              const _ExpressTag()
                            else
                              _OrderTypeBadge(isDelivery: order.isDelivery),
                            Text(
                              ' • ',
                              style: TextStyle(
                                color: _metaGray.withValues(alpha: 0.8),
                                fontWeight: FontWeight.w500,
                                fontSize: 12.5,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              order.orderId,
                              style: const TextStyle(
                                color: _metaGray,
                                fontWeight: FontWeight.w500,
                                fontSize: 11,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              ' • ',
                              style: TextStyle(
                                color: _metaGray.withValues(alpha: 0.8),
                                fontWeight: FontWeight.w500,
                                fontSize: 12.5,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              order.timeAgo,
                              style: const TextStyle(
                                color: _metaGray,
                                fontWeight: FontWeight.w500,
                                fontSize: 11,
                                height: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Builder(
                  builder: (_) {
                    final (label, color) = _statusBadge;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          height: 1.1,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (order.deliveryPartnerName != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _partnerBg,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.delivery_dining_outlined,
                      size: 16,
                      color: _partnerPurple,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${S.of(context).assignedDeliveryPartner} ',
                              style: const TextStyle(
                                color: _partnerPurple,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                            TextSpan(
                              text: '[${order.deliveryPartnerName}]',
                              style: const TextStyle(
                                color: _partnerPurple,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ] else if (_isReady && order.isDelivery) ...[
              // W-14: a ready delivery order waits for a delivery partner to
              // pick it up; the list carries no driver, so say that instead
              // of showing nothing.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _partnerBg,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.delivery_dining_outlined,
                      size: 16,
                      color: _partnerPurple,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        S.of(context).waterWaitingForDeliveryPartner,
                        style: const TextStyle(
                          color: _partnerPurple,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Items and amount ("1 Bottle (19L) • 80 MRU"), also on
                  // ready orders (W-14: the ready card showed no amount).
                  _OrderChip(
                    icon: Icons.inventory_2_outlined,
                    label: keepNumberUnitsLtr(order.itemLabel),
                  ),
                  const SizedBox(width: 8),
                  if (order.paymentLabel.isNotEmpty)
                    _OrderChip(
                      icon: order.isOnlinePayment
                          ? Icons.payments_outlined
                          : Icons.handshake_outlined,
                      label: order.paymentLabel,
                    ),
                  // Gas refills: empty cylinders the driver collects (#84).
                  if (order.emptyCylindersToCollect > 0) ...[
                    const SizedBox(width: 8),
                    _OrderChip(
                      icon: Icons.recycling_outlined,
                      label: S.of(context).gasEmptyCylindersToCollect(
                        '${order.emptyCylindersToCollect}',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (order.isScheduled) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _scheduledBg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: _scheduledBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      S.of(context).scheduled,
                      style: const TextStyle(
                        color: _scheduledBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: _scheduledBlue,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      order.scheduleDate ?? '',
                      style: const TextStyle(
                        color: _scheduledBlue,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.access_time_rounded,
                      size: 14,
                      color: _scheduledBlue,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      order.scheduleTime ?? '',
                      style: const TextStyle(
                        color: _scheduledBlue,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (_primaryActionLabel != null) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: _orange.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      if (order.status == HomeOrderStatus.accepted ||
                          _primaryActionLabel == S.current.prepareOrder) {
                        final dynamic id =
                            order.rawId ??
                            order.orderData?.id ??
                            order.orderData?.rawJson?['order_id'] ??
                            order.orderData?.rawJson?['id'] ??
                            order.orderId.replaceAll('#', '').trim();
                        if (Get.isRegistered<WaterHomeController>()) {
                          Get.find<WaterHomeController>().prepareWaterOrder(
                            id,
                            context: context,
                          );
                        }
                      } else if (order.status == HomeOrderStatus.preparing ||
                          _primaryActionLabel == S.current.markAsReady) {
                        final dynamic id =
                            order.rawId ??
                            order.orderData?.id ??
                            order.orderData?.rawJson?['order_id'] ??
                            order.orderData?.rawJson?['id'] ??
                            order.orderId.replaceAll('#', '').trim();
                        if (Get.isRegistered<WaterHomeController>()) {
                          Get.find<WaterHomeController>().markAsReadyWaterOrder(
                            id,
                            context: context,
                          );
                        }
                      } else if (order.status == HomeOrderStatus.ready &&
                          !order.isDelivery) {
                        // W-03: the button had no handler, so a ready
                        // self-pickup order could never be completed.
                        final dynamic id =
                            order.rawId ??
                            order.orderData?.id ??
                            order.orderData?.rawJson?['order_id'] ??
                            order.orderData?.rawJson?['id'] ??
                            order.orderId.replaceAll('#', '').trim();
                        if (Get.isRegistered<WaterHomeController>()) {
                          Get.find<WaterHomeController>()
                              .markWaterSelfPickupCompleted(
                                id,
                                context: context,
                              );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _orange,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _primaryActionLabel!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ),
            ] else if (_isReady && order.isDelivery) ...[
              // W-14: the ready delivery card had no action; open the
              // details, which show the assigned partner when there is one.
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => OrderDetailsView(order: order),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _orange,
                    side: const BorderSide(color: _orange),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    S.of(context).viewDetails,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ] else if (_isNewOrder) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () async {
                          final reason = await showRejectOrderSheet(context);
                          if (reason != null && reason.isNotEmpty) {
                            final dynamic id =
                                order.rawId ??
                                order.orderData?.id ??
                                order.orderData?.rawJson?['order_id'] ??
                                order.orderData?.rawJson?['id'] ??
                                order.orderId.replaceAll('#', '').trim();
                            if (context.mounted &&
                                Get.isRegistered<WaterHomeController>()) {
                              Get.find<WaterHomeController>().cancelWaterOrder(
                                id,
                                reason: reason,
                                context: context,
                              );
                            }
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _nameColor,
                          backgroundColor: Colors.white,
                          side: const BorderSide(
                            color: _rejectBorder,
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          S.of(context).reject,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: _orange.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            final dynamic id =
                                order.rawId ??
                                order.orderData?.id ??
                                order.orderData?.rawJson?['order_id'] ??
                                order.orderData?.rawJson?['id'] ??
                                order.orderId.replaceAll('#', '').trim();
                            if (Get.isRegistered<WaterHomeController>()) {
                              Get.find<WaterHomeController>().acceptWaterOrder(
                                id,
                                context: context,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _orange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            S.of(context).acceptOrder,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExpressTag extends StatelessWidget {
  const _ExpressTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD33D),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        S.of(context).waterExpressDelivery,
        softWrap: false,
        style: const TextStyle(
          color: Color(0xFF3A2A00),
          fontWeight: FontWeight.w700,
          fontSize: 11,
          height: 1.2,
        ),
      ),
    );
  }
}

class _OrderTypeBadge extends StatelessWidget {
  const _OrderTypeBadge({required this.isDelivery});

  final bool isDelivery;

  static const _metaStyle = TextStyle(
    fontWeight: FontWeight.w500,
    fontSize: 11.5,
    height: 1.2,
  );

  @override
  Widget build(BuildContext context) {
    final color = isDelivery ? _OrderCard._orange : _OrderCard._selfPickupBlue;
    final label = isDelivery
        ? S.of(context).delivery
        : S.of(context).selfPickup;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (!isDelivery) ...[
          Text('(', style: _metaStyle.copyWith(color: color)),
          const SizedBox(width: 2),
        ],
        _NeonAssetIcon(
          asset: isDelivery ? AppAssets.deliveryIcon : AppAssets.selfPickupIcon,
          size: 13,
          fallback: isDelivery
              ? Icons.delivery_dining_rounded
              : Icons.shopping_bag_outlined,
          fallbackColor: color,
        ),
        const SizedBox(width: 4),
        Text(label, softWrap: false, style: _metaStyle.copyWith(color: color)),
        if (!isDelivery) ...[
          const SizedBox(width: 2),
          Text(')', style: _metaStyle.copyWith(color: color)),
        ],
      ],
    );
  }
}

class _NeonAssetIcon extends StatelessWidget {
  const _NeonAssetIcon({
    required this.asset,
    required this.size,
    required this.fallback,
    required this.fallbackColor,
  });

  final String asset;
  final double size;
  final IconData fallback;
  final Color fallbackColor;

  @override
  Widget build(BuildContext context) {
    // Keep neon line color; make solid black background transparent.
    // Equal RGB weights so orange delivery and blue self-pickup both show.
    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        1,
        1,
        1,
        0,
        0,
      ]),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) =>
            Icon(fallback, size: size, color: fallbackColor),
      ),
    );
  }
}

class _OrderChip extends StatelessWidget {
  const _OrderChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: _OrderCard._chipBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _OrderCard._chipBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: _OrderCard._orange),
          const SizedBox(width: 6),
          Text(
            label,
            softWrap: false,
            maxLines: 1,
            style: const TextStyle(
              color: _OrderCard._orange,
              fontWeight: FontWeight.w500,
              fontSize: 12,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscriptionOrderCard extends StatelessWidget {
  const _SubscriptionOrderCard({required this.order});

  final SubscriptionOrder order;

  static const Color _orange = AppColors.primaryOrange;
  static const Color _selfPickupBlue = AppColors.selfPickupBlue;
  static const Color _nameColor = AppColors.textDark;
  static const Color _metaGray = AppColors.textSecondary;
  static const Color _avatarBg = AppColors.avatarPinkAlt;
  static const Color _avatarLetter = AppColors.avatarText;
  static const Color _newBadge = AppColors.newBadge;
  static const Color _activeBadge = AppColors.activeGreen;
  static const Color _planBg = AppColors.planPurpleAlt;
  static const Color _planPurple = AppColors.planPurple;
  static const Color _pausedAmber = AppColors.pausedAmberAlt;
  static const Color _rejectBorder = AppColors.fieldBorder;

  bool get _isActive => order.status == SubscriptionOrderStatus.active;
  bool get _isPaused => order.status == SubscriptionOrderStatus.paused;

  (String, Color) get _statusBadge {
    return switch (order.status) {
      SubscriptionOrderStatus.newOrder => (S.current.waterNewBadge, _newBadge),
      SubscriptionOrderStatus.active => (S.current.active, _activeBadge),
      SubscriptionOrderStatus.paused => (
        S.current.waterPaused.toUpperCase(),
        _orange,
      ),
      SubscriptionOrderStatus.cancelled => (
        S.current.cancelled.toUpperCase(),
        AppColors.cancelledGray,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = order.isDelivery ? _orange : _selfPickupBlue;
    final (badgeLabel, badgeColor) = _statusBadge;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SubscriptionDetailsView(order: order),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0F0F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomerAvatar(
                  image: order.customerAvatar,
                  size: 44,
                  background: _avatarBg,
                  letter: Text(
                    order.customerName[0].toUpperCase(),
                    style: const TextStyle(
                      color: _avatarLetter,
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.customerName,
                        style: const TextStyle(
                          color: _nameColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 15.5,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        keepNumberUnitsLtr(order.productLabel),
                        style: const TextStyle(
                          color: _metaGray,
                          fontWeight: FontWeight.w500,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (!order.isDelivery) ...[
                            Text(
                              '(',
                              style: TextStyle(
                                color: typeColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(width: 2),
                          ],
                          ColorFiltered(
                            colorFilter: const ColorFilter.matrix(<double>[
                              1,
                              0,
                              0,
                              0,
                              0,
                              0,
                              1,
                              0,
                              0,
                              0,
                              0,
                              0,
                              1,
                              0,
                              0,
                              1,
                              1,
                              1,
                              0,
                              0,
                            ]),
                            child: Image.asset(
                              order.isDelivery
                                  ? AppAssets.deliveryIcon
                                  : AppAssets.selfPickupIcon,
                              width: 13,
                              height: 13,
                              errorBuilder: (_, _, _) => Icon(
                                order.isDelivery
                                    ? Icons.delivery_dining
                                    : Icons.shopping_bag_outlined,
                                size: 13,
                                color: typeColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            order.isDelivery
                                ? S.of(context).delivery
                                : S.of(context).selfPickup,
                            style: TextStyle(
                              color: typeColor,
                              fontWeight: FontWeight.w500,
                              fontSize: 11.5,
                            ),
                          ),
                          if (!order.isDelivery) ...[
                            const SizedBox(width: 2),
                            Text(
                              ')',
                              style: TextStyle(
                                color: typeColor,
                                fontWeight: FontWeight.w500,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.orderId} • ${order.timeAgo}',
                        style: const TextStyle(
                          color: _metaGray,
                          fontWeight: FontWeight.w500,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    badgeLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      height: 1.1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isActive) ...[
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${S.of(context).waterNextDelivery} : ',
                            style: const TextStyle(
                              color: _metaGray,
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                            ),
                          ),
                          TextSpan(
                            text: order.nextDelivery ?? '',
                            style: const TextStyle(
                              color: _nameColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.calendar_month_outlined,
                    size: 14,
                    color: _planPurple,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${order.planName} • ${order.timeSlot}',
                    style: const TextStyle(
                      color: _planPurple,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () => ChatView.open(
                          context,
                          customerName: order.customerName,
                          customerId: order.resolvedCustomerId,
                          orderId: order.subscriptionId,
                          avatarUrl: order.customerAvatar,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _orange,
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: _orange, width: 1.2),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            S.of(context).waterChatWithCustomer,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: _orange.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () async {
                            final reason = await showPauseSubscriptionSheet(
                              context,
                            );
                            if (reason != null && context.mounted) {
                              final controller =
                                  Get.isRegistered<WaterHomeController>()
                                  ? Get.find<WaterHomeController>()
                                  : Get.put(WaterHomeController());
                              controller.pauseWaterSubscription(
                                order.subscriptionId,
                                reason: reason,
                                context: context,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _orange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.pause, size: 18),
                              const SizedBox(width: 6),
                              Text(
                                S.of(context).waterPause,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else if (_isPaused) ...[
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: _metaGray,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      S.of(context).waterPausedOn(order.pausedOn ?? ''),
                      style: const TextStyle(
                        color: _metaGray,
                        fontWeight: FontWeight.w500,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const _OutlinedPauseIcon(color: _pausedAmber, size: 14),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      order.pauseReason ?? '',
                      style: const TextStyle(
                        color: _pausedAmber,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (order.pausedByVendor)
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: () => ChatView.open(
                            context,
                            customerName: order.customerName,
                            customerId: order.resolvedCustomerId,
                            orderId: order.subscriptionId,
                            avatarUrl: order.customerAvatar,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _orange,
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: _orange, width: 1.2),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              S.of(context).waterChatWithCustomer,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: _orange.withValues(alpha: 0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              final confirmed =
                                  await _showResumeConfirmationDialog(context);
                              if (confirmed && context.mounted) {
                                final controller =
                                    Get.isRegistered<WaterHomeController>()
                                    ? Get.find<WaterHomeController>()
                                    : Get.put(WaterHomeController());
                                controller.resumeWaterSubscription(
                                  order.subscriptionId,
                                  context: context,
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _orange,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.play_arrow_rounded, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  S.of(context).waterResume,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    onPressed: () => ChatView.open(
                      context,
                      customerName: order.customerName,
                      customerId: order.resolvedCustomerId,
                      orderId: order.subscriptionId,
                      avatarUrl: order.customerAvatar,
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _orange,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: _orange, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        S.of(context).waterChatWithCustomer,
                        maxLines: 1,
                        softWrap: false,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
            ] else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '${S.of(context).waterPlan} :',
                    style: const TextStyle(
                      color: _metaGray,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _planBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.calendar_month_outlined,
                            size: 14,
                            color: _planPurple,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: order.planName,
                                    style: const TextStyle(
                                      color: _planPurple,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' - ${order.planRange}',
                                    style: TextStyle(
                                      color: _planPurple.withValues(
                                        alpha: 0.75,
                                      ),
                                      fontWeight: FontWeight.w500,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    '${S.of(context).waterTimeSlot} :',
                    style: const TextStyle(
                      color: _metaGray,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    order.timeSlot,
                    style: const TextStyle(
                      color: _nameColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    '${S.of(context).waterEstValue} :',
                    style: const TextStyle(
                      color: _metaGray,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    order.estimatedValue,
                    style: const TextStyle(
                      color: _nameColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () async {
                          final reason = await showRejectOrderSheet(context);
                          if (reason != null && context.mounted) {
                            final controller =
                                Get.isRegistered<WaterHomeController>()
                                ? Get.find<WaterHomeController>()
                                : Get.put(WaterHomeController());
                            controller.rejectWaterSubscription(
                              order.subscriptionId,
                              reason: reason,
                              context: context,
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _nameColor,
                          backgroundColor: Colors.white,
                          side: const BorderSide(
                            color: _rejectBorder,
                            width: 1,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          S.of(context).reject,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: _orange.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: () {
                            final controller =
                                Get.isRegistered<WaterHomeController>()
                                ? Get.find<WaterHomeController>()
                                : Get.put(WaterHomeController());
                            controller.acceptWaterSubscription(
                              order.subscriptionId,
                              context: context,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _orange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            S.of(context).acceptOrder,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<bool> _showResumeConfirmationDialog(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          elevation: 10,
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: InkWell(
                    onTap: () => Navigator.of(ctx).pop(false),
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      // 40 x 40 tap area (was 30); the margin is outside the border, so the
                      // box stays where it was (top padding and the gap below give it back).
                      margin: const EdgeInsetsDirectional.fromSTEB(10, 4, 0, 6),
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.borderMuted),
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: Color(0xFF7F7F7F),
                      ),
                    ),
                  ),
                ),
                Text(
                  S.of(ctx).waterResumeSubscription,
                  style: const TextStyle(
                    color: _orange,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  S.of(ctx).waterResumeSubscriptionConfirm,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textBody,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(ctx).pop(false),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.textBody,
                            side: const BorderSide(
                              color: AppColors.fieldBorder,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            S.of(ctx).no,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          onPressed: () => Navigator.of(ctx).pop(true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _orange,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            S.of(ctx).yes,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    return confirmed ?? false;
  }
}

class _OutlinedPauseIcon extends StatelessWidget {
  const _OutlinedPauseIcon({required this.color, this.size = 14});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final barWidth = size * 0.28;
    final gap = size * 0.18;

    Widget bar() {
      return Container(
        width: barWidth,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E8),
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: color, width: 1.4),
        ),
      );
    }

    return SizedBox(
      width: barWidth * 2 + gap,
      height: size,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          bar(),
          SizedBox(width: gap),
          bar(),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.selectedIndex,
    required this.onSelect,
    this.unreadChatCount = 0,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final int unreadChatCount;

  @override
  Widget build(BuildContext context) {
    final labels = [
      S.of(context).home,
      S.of(context).orders,
      S.of(context).chat,
      S.of(context).waterInventory,
      S.of(context).account,
    ];
    const assetIcons = <String?>[
      null, // Home keeps Material icon
      AppAssets.ordersIcon,
      AppAssets.chatIcon,
      AppAssets.inventoryIcon,
      AppAssets.accountIcon,
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final segment = constraints.maxWidth / labels.length;
              return SizedBox(
                width: constraints.maxWidth,
                child: Stack(
                  children: [
                    AnimatedPositionedDirectional(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      start: selectedIndex * segment + (segment - 40) / 2,
                      top: 0,
                      width: 40,
                      height: 40,
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.primaryOrange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(labels.length, (index) {
                        final selected = selectedIndex == index;
                        final asset = assetIcons[index];
                        return Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              if (index == selectedIndex) return;
                              HapticFeedback.selectionClick();
                              onSelect(index);
                            },
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: 40,
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    alignment: Alignment.center,
                                    children: [
                                      Center(
                                        child: TweenAnimationBuilder<double>(
                                          tween: Tween(end: selected ? 1 : 0),
                                          duration: const Duration(
                                            milliseconds: 280,
                                          ),
                                          curve: Curves.easeOutCubic,
                                          builder: (context, t, _) {
                                            return _NavIcon(
                                              asset: asset,
                                              fallback: Icons.home_rounded,
                                              color: Color.lerp(
                                                AppColors.navInactive,
                                                Colors.white,
                                                t,
                                              )!,
                                              size: asset == null && !selected
                                                  ? 28
                                                  : 24,
                                            );
                                          },
                                        ),
                                      ),
                                      if (index == 2 && unreadChatCount > 0)
                                        PositionedDirectional(
                                          top: -2,
                                          end: selected ? 2 : 6,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFEF4444),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            constraints: const BoxConstraints(
                                              minWidth: 16,
                                              minHeight: 16,
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              unreadChatCount > 99
                                                  ? '99+'
                                                  : unreadChatCount.toString(),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                height: 1,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 280),
                                  curve: Curves.easeOutCubic,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: selected
                                        ? AppColors.primaryOrange
                                        : AppColors.navInactive,
                                  ),
                                  child: Text(
                                    labels[index],
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.asset,
    required this.fallback,
    required this.color,
    required this.size,
  });

  final String? asset;
  final IconData fallback;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (asset == null) {
      return Icon(fallback, color: color, size: size);
    }

    return ColorFiltered(
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      child: Image.asset(
        asset!,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Icon(fallback, color: color, size: size),
      ),
    );
  }
}
