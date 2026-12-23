import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/model/batch_trip.dart';
import 'package:saimpex_vendor/resources/colors.dart';
import 'package:saimpex_vendor/resources/fonts.dart';
import 'package:saimpex_vendor/utils/bidi_text.dart';

Future<dynamic> _fetchTrip(Object orderId) async {
  final response = await DioClient().get(
    ApiEndPoints.orderBatch,
    query: {'order_id': orderId},
  );
  return response.data;
}

/// "Batch trip" on order details: this store's orders that one driver carries
/// together. Draws nothing for an order that is not in a batch.
///
/// Loads itself, then again on every push and every 30 seconds while its page
/// is the one on screen. Call [BatchTripCardState.reload] on pull-to-refresh.
class BatchTripCard extends StatefulWidget {
  const BatchTripCard({
    super.key,
    required this.orderId,
    required this.onOpenOrder,
    this.onChanged,
    this.margin = const EdgeInsets.only(top: 16),
    this.load,
    this.pushes,
  });

  final Object? orderId;

  /// Opens another order of the trip.
  final ValueChanged<int> onOpenOrder;

  /// The trip after each load; null when the order is not in one.
  final ValueChanged<BatchTrip?>? onChanged;

  /// Space around the card; not used while there is no card.
  final EdgeInsetsGeometry margin;

  /// For tests: the server's answer, and the push signal.
  final Future<dynamic> Function(Object orderId)? load;
  final Stream<Object?>? pushes;

  @override
  State<BatchTripCard> createState() => BatchTripCardState();
}

class BatchTripCardState extends State<BatchTripCard>
    with AutomaticKeepAliveClientMixin {
  /// Keeps refreshing while scrolled out of view: laundry's button at the
  /// bottom of the page depends on it.
  @override
  bool get wantKeepAlive => true;

  static const _every = Duration(seconds: 30);
  static const _green = Color(0xFF16A34A);
  static const _grey = Color(0xFF9CA3AF);
  static const _ink = Color(0xFF333E63);

  BatchTrip? _trip;
  Timer? _timer;
  Timer? _pushDebounce;
  StreamSubscription<Object?>? _pushSub;

  /// Only the newest request may change the card.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    reload();
    _timer = Timer.periodic(_every, (_) {
      final state = WidgetsBinding.instance.lifecycleState;
      final inFront = ModalRoute.of(context)?.isCurrent ?? true;
      if (inFront && (state == null || state == AppLifecycleState.resumed)) {
        reload();
      }
    });
    _pushSub = (widget.pushes ?? FirebaseMessaging.onMessage).listen((_) {
      // Several pushes can arrive together; one refresh is enough.
      _pushDebounce?.cancel();
      _pushDebounce = Timer(const Duration(milliseconds: 800), reload);
    });
  }

  @override
  void didUpdateWidget(BatchTripCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ('${oldWidget.orderId}' != '${widget.orderId}') {
      _trip = null;
      reload();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pushDebounce?.cancel();
    _pushSub?.cancel();
    super.dispose();
  }

  Future<void> reload() async {
    final orderId = widget.orderId;
    if (orderId == null || '$orderId'.isEmpty) return;
    final request = ++_request;
    try {
      final trip = BatchTrip.fromResponse(
        await (widget.load ?? _fetchTrip)(orderId),
      );
      if (!mounted || request != _request) return;
      setState(() => _trip = trip);
      widget.onChanged?.call(trip);
    } catch (e) {
      // Extra information only: keep what is shown and try again later.
      debugPrint('orderBatch: $e');
    }
  }

  String _statusText(S s, BatchTrip trip) => switch (trip.status) {
    'waiting' => s.batchTripWaitingForDriver,
    'completed' => s.batchTripCompleted,
    _ => s.batchTripAssigned,
  };

  TextStyle _style(Color color, {double size = 12, FontWeight? weight}) =>
      appFont(
        'Rubik',
        fontSize: size,
        fontWeight: weight ?? FontWeight.w500,
        color: color,
      );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final trip = _trip;
    if (trip == null || trip.orders.isEmpty) return const SizedBox.shrink();
    final s = S.of(context);
    final done = trip.status == 'completed';
    final statusColor = done ? _green : colorPrimary;
    return Container(
      width: double.infinity,
      margin: widget.margin,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.route_outlined, size: 18, color: colorPrimary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.batchTripTitle('${trip.id}'),
                  style: _style(_ink, size: 14, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusText(s, trip),
                  style: _style(statusColor, size: 11, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (trip.driverName.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              s.batchTripDriver(trip.driverName),
              style: _style(_ink, size: 13),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            '${s.batchTripPickedUp('${trip.pickedUpCount}', '${trip.ordersCount}')}'
            ' · '
            '${s.batchTripDelivered('${trip.deliveredCount}', '${trip.ordersCount}')}',
            style: _style(const Color(0xFF6B7280)),
          ),
          const SizedBox(height: 10),
          for (final order in trip.orders) _orderRow(s, order),
          if (!trip.allPickedUp && !done) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 15, color: _grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    s.batchTripDriverWaits,
                    style: _style(const Color(0xFF6B7280)),
                  ),
                ),
              ],
            ),
          ],
          if (trip.otherStoreOrders > 0) ...[
            const SizedBox(height: 8),
            Text(
              s.batchTripOtherStores('${trip.otherStoreOrders}'),
              style: _style(const Color(0xFF6B7280)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _orderRow(S s, BatchTripOrder order) {
    final language = Localizations.localeOf(context).languageCode;
    final statusColor = order.isCancelled
        ? _grey
        : order.isDelivered
        ? _green
        : colorPrimary;
    final row = Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: order.isThisOrder ? const Color(0xFFFFF4EE) : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Text(
              '${order.position}',
              style: _style(_grey, weight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ltrIsolate(order.orderCode),
                  style: _style(
                    order.isCancelled ? _grey : _ink,
                    size: 13,
                    weight: FontWeight.w600,
                  ).copyWith(
                    decoration: order.isCancelled
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (order.customerName.isNotEmpty)
                  Text(
                    order.customerName,
                    style: _style(
                      order.isCancelled ? _grey : const Color(0xFF6B7280),
                    ),
                  ),
                if (order.isThisOrder)
                  Text(
                    s.batchTripThisOrder,
                    style: _style(colorPrimary, size: 11),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              order.statusLabel(language),
              textAlign: TextAlign.end,
              style: _style(statusColor, weight: FontWeight.w600),
            ),
          ),
          SizedBox(
            width: 20,
            child: order.isThisOrder
                ? null
                : const Icon(Icons.chevron_right, size: 18, color: _grey),
          ),
        ],
      ),
    );
    if (order.isThisOrder || order.orderId == 0) return row;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onOpenOrder(order.orderId);
        },
        child: row,
      ),
    );
  }
}

/// A list card's "Mark as Delivered": taken away while a batch driver has the
/// order, because the server then refuses it from the store.
class HiddenOnDriverTrip extends StatefulWidget {
  const HiddenOnDriverTrip({
    super.key,
    required this.order,
    required this.orderId,
    required this.child,
    this.load,
  });

  /// The list's order object. A refreshed list brings new ones, and the trip
  /// is then asked for again.
  final Object order;
  final Object orderId;
  final Widget child;

  /// For tests: the server's answer.
  final Future<dynamic> Function(Object orderId)? load;

  @override
  State<HiddenOnDriverTrip> createState() => _HiddenOnDriverTripState();
}

class _HiddenOnDriverTripState extends State<HiddenOnDriverTrip> {
  bool _hidden = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void didUpdateWidget(HiddenOnDriverTrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ('${oldWidget.orderId}' != '${widget.orderId}') _hidden = false;
    if (!identical(oldWidget.order, widget.order)) _check();
  }

  Future<void> _check() async {
    final request = ++_request;
    try {
      final trip = BatchTrip.fromResponse(
        await (widget.load ?? _fetchTrip)(widget.orderId),
      );
      if (!mounted || request != _request) return;
      setState(() => _hidden = trip?.hasDriver ?? false);
    } catch (e) {
      // The server still refuses with its own message.
      debugPrint('orderBatch: $e');
    }
  }

  @override
  Widget build(BuildContext context) =>
      _hidden ? const SizedBox.shrink() : widget.child;
}
