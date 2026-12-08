/// BUG-028: the time a vendor has to accept a new order. The server returns
/// `accept_timeout_minutes` and `server_time` on `home`; the default is 24 h,
/// so the countdown only shows when the limit is under an hour (otherwise it
/// would be a meaningless "23:59:59").
class AcceptDeadline {
  static int? _minutes;
  static Duration _skew = Duration.zero;

  /// Reads the two fields from the `home` response data.
  static void update(Map<String, dynamic> json) {
    final m = int.tryParse('${json['accept_timeout_minutes'] ?? ''}');
    _minutes = (m != null && m > 0) ? m : null;
    final server = DateTime.tryParse(
      '${'${json['server_time'] ?? ''}'.replaceFirst(' ', 'T')}Z',
    );
    // Server time is UTC (Mauritania); use it so a wrong phone clock does not
    // shift the countdown.
    _skew = server != null
        ? server.difference(DateTime.now().toUtc())
        : Duration.zero;
  }

  /// The moment this order must be accepted by, or null when no countdown
  /// should show (default 24 h limit, or an unknown placed time).
  static DateTime? deadlineFor(String? placedAt) {
    final minutes = _minutes;
    if (minutes == null || minutes >= 60) return null;
    final placed = DateTime.tryParse(placedAt ?? '');
    if (placed == null) return null;
    return placed.toUtc().add(Duration(minutes: minutes));
  }

  /// Time left, by the server's clock.
  static Duration remaining(DateTime deadline) =>
      deadline.difference(DateTime.now().toUtc().add(_skew));
}
