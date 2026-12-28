import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Replaces every screen with [home], then opens [page] on top of it.
///
/// [page] waits until [home] is built. GetX ties the controllers a screen
/// creates to the current route; opened together, Home's controllers belonged
/// to the page and were deleted with it ("ProfileController not found" when
/// going back to Home, APP-VND-01).
Future<void> openOverHome(
  Widget Function() home,
  Widget Function() page,
) async {
  Get.offAll(home);
  await WidgetsBinding.instance.endOfFrame;
  if (Get.context == null) return;
  Get.to(page);
}
