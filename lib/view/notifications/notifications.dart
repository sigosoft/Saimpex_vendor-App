import 'package:saimpex_vendor/utils/utils.dart';
import 'package:saimpex_vendor/view/home/vendor_order_details.dart';
import 'package:saimpex_vendor/utils/widgets/activity_notifications_section.dart';
import 'package:saimpex_vendor/utils/widgets/announcement_tag.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_state_manager/src/simple/get_state.dart';
import 'package:intl/intl.dart' show DateFormat;
import '../../controller/notification_controller.dart';
import '../../generated/l10n.dart';
import '../../resources/colors.dart';
import '../../utils/widgets/custom_app_bar.dart';
import '../../utils/widgets/common_background.dart';
import '../../utils/widgets/no_data_widget.dart';
import '../shimmer_loading/shimmer_notification.dart';
import 'notification.dart' show FCM;

class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  @override
  void initState() {
    super.initState();
    Get.put(NotificationController(), permanent: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<NotificationController>().getNotifications(context);
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<NotificationController>()) {
      Get.delete<NotificationController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = FlutterLocalization.instance;

    return Directionality(
      textDirection: localization.currentLocale?.languageCode == "ar"
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: CommonBackground(
        backgroundColor: Colors.white,
        appBar: CustomAppBar(title: S.of(context).notifications,onTap: (){Get.back();},),
        child: Column(children: [
          // Orders waiting for acceptance (§6.44, V18).
          ActivityNotificationsSection(
            onTap: (r) {
              final id = r['order_id']?.toString();
              if (r['kind'] == 'new_order' && id != null && id != 'null') {
                Get.to(() => VendorOrderDetails(orderId: id));
              }
            },
          ),
          Expanded(child: GetBuilder<NotificationController>(
          builder: (controller) {
            if (controller.isLoading) {
              return const ShimmerNotification();
            }
            if (controller.notificationList.isEmpty) {
              return NoDataWidget(
                  context,
                  S.of(context).noNotifications,
                  S.of(context).noNotificationsFound,
                  "lib/assets/images/nonotifications.png",
              );
            }
            return ListView.separated(
              controller: controller.scrollController,
              padding: const EdgeInsets.only(
                left: 15,
                right: 15,
                bottom: 15,
                top: 10,
              ),
              itemCount: controller.notificationList.length +
                  (controller.isLoadMoreRunning ? 1 : 0),
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                // Show loading indicator at the end when loading more
                if (index == controller.notificationList.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator(color: colorPrimary,)),
                  );
                }

                final notification = controller.notificationList[index];
                String? content = notification.contentEn.toString();
                if (localization.currentLocale!.languageCode == "ar") {
                  content = notification.contentAr!.isNotEmpty
                      ? notification.contentAr
                      : notification.contentEn;
                } else if (localization.currentLocale!.languageCode == "fr") {
                  content = notification.contentFr!.isNotEmpty
                      ? notification.contentFr
                      : notification.contentEn;
                }
                // Backend #179: a notification about an order opens it (same
                // routing as a push tap): the whole card and "View details".
                final linkId = notification.linkId;
                final VoidCallback? open =
                    notification.linkType == 'order' && linkId != null
                        ? () => FCM.navigateToAcceptOrderIfLoggedIn(
                              notificationData: {
                                'order_id': '$linkId',
                                if (notification.orderCode != null)
                                  'order_code': notification.orderCode,
                              },
                            )
                        : null;
                return NotificationItem(
                  context: context,
                  message: content,
                  icon: _iconFor(
                    '${notification.titleText ?? ''} ${notification.contentEn ?? ''}',
                  ),
                  time: _formatNotificationTime(
                    notification.createdAt.toString(),
                    notification.time.toString(),
                    notification.date.toString(),
                  ),
                  onOpen: open,
                  announcement: isSentToEveryone(notification.userId),
                );
              },
            );
          },
        )),
        ]),
      ),
    );
  }

  String _formatNotificationTime(String createdAt, String time, String date) {
    try {
      DateTime dateTime;

      // First, try to use notificationsCreatedAt (full datetime string)
      if (createdAt.isNotEmpty) {
        try {
          dateTime = toMauritaniaTime(DateTime.parse(createdAt));
          return appDateFormat('h:mm a').format(dateTime);
        } catch (e) {
          debugPrint("Failed to parse createdAt: $e");
        }
      }

      // Fallback: Try combining date and time
      if (date.isNotEmpty && time.isNotEmpty) {
        try {
          dateTime = toMauritaniaTime(DateTime.parse("$date $time"));
          return appDateFormat('h:mm a').format(dateTime);
        } catch (e) {
          // If that fails, try parsing just the time with today's date
          try {
            final now = mauritaniaNow();
            final parsedTime = DateFormat("HH:mm").parse(time);
            dateTime = DateTime(
              now.year,
              now.month,
              now.day,
              parsedTime.hour,
              parsedTime.minute,
            );
            return appDateFormat('h:mm a').format(dateTime);
          } catch (e2) {
            // If time parsing fails, try parsing the date
            try {
              dateTime = DateTime.parse(date);
              return appDateFormat('h:mm a').format(dateTime);
            } catch (e3) {
              // Return original time if all parsing fails
            }
          }
        }
      } else if (time.isNotEmpty) {
        // If only time is available, parse it with today's date
        try {
          final now = mauritaniaNow();
          final parsedTime = DateFormat("HH:mm").parse(time);
          dateTime = DateTime(
            now.year,
            now.month,
            now.day,
            parsedTime.hour,
            parsedTime.minute,
          );
          return appDateFormat('h:mm a').format(dateTime);
        } catch (e) {
          // If time is not in HH:mm format, try parsing as full datetime
          try {
            dateTime = DateTime.parse(time);
            return appDateFormat('h:mm a').format(dateTime);
          } catch (e2) {
            // Return original if parsing fails
          }
        }
      } else if (date.isNotEmpty) {
        // If only date is available
        try {
          dateTime = DateTime.parse(date);
          return appDateFormat('h:mm a').format(dateTime);
        } catch (e) {
          // Return original if parsing fails
        }
      }

      // If all parsing attempts fail, return the original time or date
      return time.isNotEmpty ? time : (date.isNotEmpty ? date : "");
    } catch (e) {
      debugPrint("Error formatting notification time: $e");
      return time.isNotEmpty ? time : (date.isNotEmpty ? date : "");
    }
  }

  /// Icon by notification kind, from the English title/text the server sends.
  IconData _iconFor(String text) {
    final t = text.toLowerCase();
    if (t.contains('cancel') || t.contains('reject')) return Icons.cancel_outlined;
    if (t.contains('delivered') || t.contains('completed')) {
      return Icons.check_circle_outline;
    }
    if (t.contains('picked')) return Icons.shopping_bag_outlined;
    if (t.contains('delivery started') ||
        t.contains('on the way') ||
        t.contains('out for delivery')) {
      return Icons.delivery_dining_outlined;
    }
    if (t.contains('driver')) return Icons.two_wheeler_outlined;
    if (t.contains('message') || t.contains('chat')) {
      return Icons.chat_bubble_outline;
    }
    if (t.contains('payout') || t.contains('payment')) {
      return Icons.account_balance_wallet_outlined;
    }
    if (t.contains('order')) return Icons.receipt_long_outlined;
    return Icons.notifications_none;
  }

  /// Compact card: icon, message, then "View details" (start) and the time
  /// (end) on one row inside the card. The whole card opens the order.
  Widget NotificationItem({
    required BuildContext context,
    required String? message,
    required String time,
    required IconData icon,
    VoidCallback? onOpen,
    bool announcement = false,
  }) {
    return Material(
      color: Colors.white,
      elevation: 1,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colorPrimary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  announcement ? Icons.campaign_outlined : icon,
                  size: 18,
                  color: colorPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (announcement) const AnnouncementTag(),
                    Text(
                      message ?? '',
                      style: appFont('Rubik', fontSize: 13, color: Colors.black),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (onOpen != null)
                          Text(
                            S.of(context).viewDetails,
                            style: appFont(
                              'Rubik',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: colorPrimary,
                            ),
                          ),
                        const Spacer(),
                        Text(
                          time,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: appFont(
                            'Rubik',
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}
