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

/// Push types that are never a new order. `order_status_changed` is what the
/// kitchen's Prepare / Ready now send (backend #206), `chat_message` is a
/// customer's chat message (backend #219): its title is the customer's name
/// and its body the message, which may well contain the word "order".
const Set<String> _notNewOrderTypes = {
  orderUpdatePushType,
  'order_status_changed',
  'chat_message',
  ...prescriptionPushTypes,
};

/// A customer sent a prescription, declined its quotation or withdrew it
/// (backend PharmacyPrescriptionAlert, Jan 2027). Carry `prescription_id`; a
/// tap opens that prescription.
const Set<String> prescriptionPushTypes = {
  'prescription_request',
  'prescription_declined',
  'prescription_cancelled',
};

/// Prescription a row of the notification list is about, or null (backend:
/// `link_type` "prescription" with `link_id`, and `prescription_id`).
int? notificationPrescriptionId(Map<dynamic, dynamic> row) {
  final id = int.tryParse(row['prescription_id']?.toString() ?? '') ??
      (row['link_type']?.toString() == 'prescription'
          ? int.tryParse(row['link_id']?.toString() ?? '')
          : null);
  return id != null && id > 0 ? id : null;
}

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
  if (_notNewOrderTypes.contains(type)) return false;
  if (isCancellationPush(title: title, body: body, status: status)) {
    return false;
  }
  // A new laundry / car wash / cleaning / gas booking (backend `main`, 3 Dec)
  // rings like a new order (HS-15: no alert for new bookings).
  if (type == 'new_order_request' ||
      type == 'order_request' ||
      type == 'new_service_booking') {
    return true;
  }
  final text = '${title ?? ''} ${body ?? ''}'.toLowerCase();
  return hasOrderInfo || text.contains('order');
}
