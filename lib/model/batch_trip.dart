int _int(dynamic v) => int.tryParse('${v ?? ''}') ?? 0;
bool _bool(dynamic v) => v == true || v == 1 || v == '1' || v == 'true';
String _text(dynamic v) {
  final s = v?.toString().trim() ?? '';
  return s == 'null' ? '' : s;
}

/// One order of a [BatchTrip], as `GET orderBatch` lists it.
class BatchTripOrder {
  const BatchTripOrder({
    required this.position,
    required this.orderId,
    required this.orderCode,
    required this.isThisOrder,
    required this.status,
    required this.customerName,
    required this.labels,
  });

  factory BatchTripOrder.fromJson(Map json) => BatchTripOrder(
    position: _int(json['position']),
    orderId: _int(json['order_id']),
    orderCode: _text(json['order_code']),
    isThisOrder: _bool(json['is_this_order']),
    status: _int(json['status']),
    customerName: _text(json['customer_name']),
    labels: {
      'en': _text(json['status_label']),
      'fr': _text(json['status_label_fr']),
      'ar': _text(json['status_label_ar']),
    },
  );

  final int position;
  final int orderId;
  final String orderCode;
  final bool isThisOrder;
  final int status;
  final String customerName;
  final Map<String, String> labels;

  bool get isCancelled => status == 10;
  bool get isDelivered => status == 9;

  /// The server's status text in the app language, else in English.
  String statusLabel(String languageCode) {
    final label = labels[languageCode] ?? '';
    return label.isNotEmpty ? label : labels['en'] ?? '';
  }
}

/// Several orders one driver carries on one trip (`GET orderBatch`). Only this
/// store's own orders are listed; the others are just counted.
class BatchTrip {
  const BatchTrip({
    required this.id,
    required this.status,
    required this.driverId,
    required this.driverName,
    required this.ordersCount,
    required this.otherStoreOrders,
    required this.pickedUpCount,
    required this.deliveredCount,
    required this.allPickedUp,
    required this.orders,
  });

  final int id;

  /// `waiting` (no driver yet), `assigned` or `completed`.
  final String status;
  final int? driverId;
  final String driverName;
  final int ordersCount;
  final int otherStoreOrders;
  final int pickedUpCount;
  final int deliveredCount;
  final bool allPickedUp;
  final List<BatchTripOrder> orders;

  bool get hasDriver => driverId != null;

  /// The trip of a successful [body], or null when the order is not in one.
  /// Throws when the server did not answer the question.
  static BatchTrip? fromResponse(dynamic body) {
    if (body is! Map || !_bool(body['status'])) {
      throw const FormatException('orderBatch: no answer');
    }
    final data = body['data'];
    final batch = data is Map ? data['batch'] : null;
    if (batch is! Map) return null;
    final driver = batch['driver'];
    final orders = batch['orders'];
    return BatchTrip(
      id: _int(batch['batch_id']),
      status: _text(batch['status']),
      driverId: driver is Map ? _int(driver['id']) : null,
      driverName: driver is Map ? _text(driver['name']) : '',
      ordersCount: _int(batch['orders_count']),
      otherStoreOrders: _int(batch['other_store_orders']),
      pickedUpCount: _int(batch['picked_up_count']),
      deliveredCount: _int(batch['delivered_count']),
      allPickedUp: _bool(batch['all_picked_up']),
      orders: [
        if (orders is List)
          for (final o in orders)
            if (o is Map) BatchTripOrder.fromJson(o),
      ],
    );
  }
}
