/// True when a push is about a cancelled order, not a new one.
///
/// The backend sends a customer's cancellation with the new-order type
/// "other_order_request" and the title "Order Cancelled!" (customer
/// OrderController::cancelOrder), so the type alone cannot tell them apart.
/// Matched on the status (10 = cancelled) or the cancel wording in the
/// title / body (English, French, Arabic).
bool isCancellationPush({String? title, String? body, Object? status}) {
  if (status?.toString().trim() == '10') return true;
  final text = '${title ?? ''} ${body ?? ''}'.toLowerCase();
  const words = ['cancel', 'annul', 'ألغ', 'الغاء', 'إلغاء'];
  return words.any(text.contains);
}

/// Push type the backend uses for changes to an existing order: a customer's
/// cancellation, the kitchen's "Order preparation started!" and "Order is
/// ready for pickup!" (kitchen OrderController). New orders come as
/// "new_order_request" (VendorNewOrderNotifier), so this type never means a
/// new order.
const String orderUpdatePushType = 'other_order_request';

/// True for a push the server marks `silent = "1"`: the restaurant's delivery
/// updates after pickup (picked up, delivery started, delivery completed).
/// They get no sound and no pop-up; the vendor reads them only in the in-app
/// notification log (client meeting, 7 Dec 2026).
bool isSilentPush(Map<String, dynamic> data) =>
    data['silent']?.toString().trim() == '1';

/// True when a push announces a new order (ring, "New order!" popup).
///
/// Status updates on an existing order are not new orders, even though they
/// carry an order id and the word "order": the kitchen's Prepare / Ready
/// rang "New order!" for orders already accepted (phone test, 1 Dec 2026,
/// ORD-001593).
bool isNewOrderPush({
  String? type,
  String? title,
  String? body,
  Object? status,
  bool hasOrderInfo = false,
}) {
  if (type == orderUpdatePushType) return false;
  if (isCancellationPush(title: title, body: body, status: status)) {
    return false;
  }
  if (type == 'new_order_request' || type == 'order_request') return true;
  final text = '${title ?? ''} ${body ?? ''}'.toLowerCase();
  return hasOrderInfo || text.contains('order');
}
