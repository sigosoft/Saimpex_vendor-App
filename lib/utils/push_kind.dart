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
