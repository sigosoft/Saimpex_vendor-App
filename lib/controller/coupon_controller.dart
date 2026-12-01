import 'dart:async';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/api_message.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import '../utils/utils.dart';

class CouponController extends GetxController {
  bool isLoading = false;
  List<dynamic> couponsList = [];
  bool hasNextPage = true;
  bool isLoadMoreRunning = false;
  int page = 1;

  Future<void> fetchCoupons({bool loadMore = false}) async {
    try {
      if (!loadMore) {
        isLoading = true;
        page = 1;
        couponsList.clear();
        hasNextPage = true;
        isLoadMoreRunning = false;
        update();
      } else {
        if (isLoadMoreRunning) return;
        isLoadMoreRunning = true;
        update();
      }

      var token = await getSavedObject("token");
      DioClient().updateToken(token ?? "");

      final String fullUrl =
          "${ApiConfigs.BASE_URL}${ApiEndPoints.coupons}?limit=10";

      // Console log request details
      debugPrint("--- [COUPONS API REQUEST] ---");
      debugPrint("URL: $fullUrl");
      debugPrint("Headers: ${DioClient().dio.options.headers}");

      final response = await DioClient().get(
        ApiEndPoints.coupons,
        query: {"limit": "10", "page": page.toString()},
      );

      // Console log response details
      debugPrint("--- [COUPONS API RESPONSE] ---");
      debugPrint("Status Code: ${response.statusCode}");
      debugPrint("Headers: ${response.headers}");
      debugPrint("Data: ${response.data}");

      if (response.data['status'] == true ||
          response.data['status'].toString() == 'true') {
        final dataStr = response.data['data']?['coupons'];
        final newData = dataStr?['data'] as List? ?? [];
        final currentPage = dataStr?['current_page'] ?? 1;
        final lastPage = dataStr?['last_page'] ?? 1;

        if (loadMore) {
          couponsList.addAll(newData);
        } else {
          couponsList = newData;
        }

        if (currentPage >= lastPage) {
          hasNextPage = false;
        } else {
          hasNextPage = true;
          page++;
        }
      } else {
        hasNextPage = false;
      }
    } catch (error) {
      debugPrint("fetchCoupons Error: $error");
      hasNextPage = false;
    } finally {
      isLoading = false;
      isLoadMoreRunning = false;
      update();
    }
  }

  Future<void> addCoupon({
    required BuildContext context,
    required String name,
    required String code,
    required int type,
    required String discountValue,
    required String count,
    required String validUpto,
  }) async {
    try {
      showLoadingDialog(context);

      var token = await getSavedObject("token");
      DioClient().updateToken(token ?? "");

      final Map<String, dynamic> body = {
        "name": name,
        "code": code,
        "type": type,
        "discount_value": discountValue,
        "count": count,
        "valid_upto": validUpto,
      };

      // Console log request
      debugPrint("--- [ADD COUPON API REQUEST] ---");
      debugPrint("URL: ${ApiConfigs.BASE_URL}${ApiEndPoints.addCoupon}");
      debugPrint("Body: $body");

      final response = await DioClient().post(
        ApiEndPoints.addCoupon,
        body: body,
      );

      // Console log response
      debugPrint("--- [ADD COUPON API RESPONSE] ---");
      debugPrint("Data: ${response.data}");

      // Close the loading dialog
      Get.back();

      final resData = response.data;
      final bool isSuccess =
          resData['status'].toString() == 'true' || resData['status'] == true;
      final String toastMessage = ApiMessage.localOr(
        resData,
        isSuccess ? S.current.rmCouponAdded : S.current.rmCouponAddFailed,
      );

      _showResponseToast(toastMessage);

      if (isSuccess) {
        fetchCoupons(); // Refresh the list
        Get.back(); // Return to Coupons list screen
      }
    } catch (error) {
      Get.back();
      _showResponseToast(friendlyError(error));
      debugPrint("addCoupon Error: $error");
    }
  }

  Future<void> updateCoupon({
    required BuildContext context,
    required int couponId,
    required String name,
    required String code,
    required int type,
    required String discountValue,
    required String count,
    required String validUpto,
  }) async {
    try {
      showLoadingDialog(context);

      var token = await getSavedObject("token");
      DioClient().updateToken(token ?? "");

      final Map<String, dynamic> body = {
        "coupon_id": couponId,
        "name": name,
        "code": code,
        "type": type,
        "discount_value": discountValue,
        "count": count,
        "valid_upto": validUpto,
      };

      // Console log request
      debugPrint("--- [UPDATE COUPON API REQUEST] ---");
      debugPrint("URL: ${ApiConfigs.BASE_URL}${ApiEndPoints.updateCoupon}");
      debugPrint("Body: $body");

      final response = await DioClient().post(
        ApiEndPoints.updateCoupon,
        body: body,
      );

      // Console log response
      debugPrint("--- [UPDATE COUPON API RESPONSE] ---");
      debugPrint("Data: ${response.data}");

      // Close the loading dialog
      Get.back();

      final resData = response.data;
      final bool isSuccess =
          resData['status'].toString() == 'true' || resData['status'] == true;
      final String toastMessage = ApiMessage.localOr(
        resData,
        isSuccess ? S.current.rmCouponUpdated : S.current.rmCouponUpdateFailed,
      );

      _showResponseToast(toastMessage);

      if (isSuccess) {
        fetchCoupons(); // Refresh the list
        Get.back(); // Return to Coupons list screen
      }
    } catch (error) {
      Get.back();
      _showResponseToast(friendlyError(error));
      debugPrint("updateCoupon Error: $error");
    }
  }

  Future<void> deleteCoupon({
    required BuildContext context,
    required int couponId,
  }) async {
    try {
      showLoadingDialog(context);

      var token = await getSavedObject("token");
      DioClient().updateToken(token ?? "");

      final Map<String, dynamic> body = {"coupon_id": couponId};

      // Console log request
      debugPrint("--- [DELETE COUPON API REQUEST] ---");
      debugPrint("URL: ${ApiConfigs.BASE_URL}${ApiEndPoints.deleteCoupon}");
      debugPrint("Body: $body");

      final response = await DioClient().post(
        ApiEndPoints.deleteCoupon,
        body: body,
      );

      // Console log response
      debugPrint("--- [DELETE COUPON API RESPONSE] ---");
      debugPrint("Data: ${response.data}");

      // Close the loading dialog
      Get.back();

      final resData = response.data;
      final bool isSuccess =
          resData['status'].toString() == 'true' || resData['status'] == true;
      final String toastMessage = ApiMessage.localOr(
        resData,
        isSuccess ? S.current.rmCouponDeleted : S.current.rmCouponDeleteFailed,
      );

      _showResponseToast(toastMessage);

      if (isSuccess) {
        fetchCoupons(); // Refresh the list
      }
    } catch (error) {
      Get.back();
      _showResponseToast(friendlyError(error));
      debugPrint("deleteCoupon Error: $error");
    }
  }

  Future<void> updateCouponStatus(
    BuildContext context,
    int couponId,
    int status,
  ) async {
    try {
      showLoadingDialog(context);

      var token = await getSavedObject("token");
      DioClient().updateToken(token ?? "");

      // Use the provided parameters in the query
      final response = await DioClient()
          .get(
            ApiEndPoints.updateCouponStatus,
            query: {
              "coupon_id": couponId.toString(),
              "status": status.toString(),
            },
          )
          .timeout(const Duration(seconds: 10));

      // Close the loading dialog
      Get.back();

      final resData = response.data;
      final bool isSuccess =
          resData['status'].toString() == 'true' || resData['status'] == true;
      final String toastMessage = ApiMessage.localOr(
        resData,
        isSuccess
            ? S.current.mgmtStatusUpdated
            : S.current.mgmtStatusUpdateFailed,
      );

      _showResponseToast(toastMessage);

      if (isSuccess) {
        fetchCoupons(); // Refresh the list
      }
    } catch (error) {
      Get.back();
      _showResponseToast(friendlyError(error));
      debugPrint("updateCouponStatus Error: $error");
    } finally {
      update();
    }
  }

  void _showResponseToast(String message) {
    final ctx = Get.overlayContext ?? Get.context;
    if (ctx != null) {
      try {
        showToast(ctx, message);
      } catch (e) {
        Fluttertoast.showToast(
          msg: message,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.black,
          textColor: Colors.white,
        );
      }
    } else {
      Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.black,
        textColor: Colors.white,
      );
    }
  }
}
