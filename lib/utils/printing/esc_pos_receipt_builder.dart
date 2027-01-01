import 'package:saimpex_vendor/utils/payment_type.dart';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:saimpex_vendor/model/OrderDetailsModel.dart';

class EscPosReceiptBuildResult {
  final List<int> bytes80mm;
  final List<int> bytes58mm;
  final String preview;

  const EscPosReceiptBuildResult({
    required this.bytes80mm,
    required this.bytes58mm,
    required this.preview,
  });
}

class EscPosReceiptBuilder {
  static const int _lineWidth80mm = 48;
  static const int _lineWidth58mm = 32;

  // Printer paper widths in dots (203 dpi)
  static const int _paperDots80mm = 576;
  static const int _paperDots58mm = 384;

  // Logo print width in pixels
  static const int _logoWidth80mm = 220;
  static const int _logoWidth58mm = 180;

  Future<EscPosReceiptBuildResult> buildReceipt(
    Data data, {
    String? vendorName,
    int feedLines = 6,
    bool withCut = true,
  }) async {
    // Pre-load logo bytes for both paper sizes
    final logoBytes80 = await _buildLogoBytes(_logoWidth80mm, _paperDots80mm);
    final logoBytes58 = await _buildLogoBytes(_logoWidth58mm, _paperDots58mm);

    final previewLines = <String>[];

    List<int> buildForWidth(bool is58mm) {
      final bytes = <int>[];
      final lineWidth = is58mm ? _lineWidth58mm : _lineWidth80mm;
      final logoBytes = is58mm ? logoBytes58 : logoBytes80;

      void addBytes(List<int> value) => bytes.addAll(value);

      void addText(String text) {
        // latin1.encode throws on anything above U+00FF (curly quotes, Arabic names).
        addBytes(latin1.encode(latin1Safe('$text\n')));
        if (!is58mm) previewLines.add(text);
      }

      // Break on words here; the printer itself breaks in the middle of one.
      void addWrapped(String text, [int? width]) =>
          _wrap(text, width ?? lineWidth).forEach(addText);

      void center() => addBytes(const [0x1B, 0x61, 0x01]);
      void left() => addBytes(const [0x1B, 0x61, 0x00]);
      void bold(bool on) => addBytes([0x1B, 0x45, on ? 0x01 : 0x00]);
      void doubleSize(bool on) =>
          addBytes([0x1D, 0x21, on ? 0x11 : 0x00]); // GS ! : double W+H
      void reverseVideo(bool on) =>
          addBytes([0x1D, 0x42, on ? 0x01 : 0x00]); // GS B

      // ── Init printer ──────────────────────────────────────────────────
      addBytes(const [0x1B, 0x40]);

      // ── LOGO ──────────────────────────────────────────────────────────
      center();
      if (logoBytes.isNotEmpty) {
        addBytes(logoBytes);
        addText(''); // newline after logo
      }

      // ── VENDOR / RESTAURANT NAME ───────────────────────────────────────
      final vName = (vendorName?.trim().isNotEmpty == true)
          ? vendorName!.trim()
          : '';
      if (vName.isNotEmpty) {
        center();
        bold(true);
        if (!is58mm) doubleSize(true);
        // Double-width characters take two columns.
        addWrapped(vName, is58mm ? lineWidth : lineWidth ~/ 2);
        if (!is58mm) doubleSize(false);
        bold(false);
      }

      // ── ORDER CODE ────────────────────────────────────────────────────
      center();
      final orderCode = (data.orderCode?.trim().isNotEmpty == true)
          ? data.orderCode!.trim()
          : '#${data.id ?? '-'}';
      addText(orderCode);

      // ── ORDER TYPE BADGE (inverted / black box) ────────────────────────
      center();
      bold(true);
      reverseVideo(true);
      final typeLabel = _orderTypeLabel(data.type);
      // Pad to create the "badge" width effect
      final badgeWidth = is58mm ? 16 : 20;
      final badge = typeLabel
          .padLeft((badgeWidth + typeLabel.length) ~/ 2)
          .padRight(badgeWidth);
      addText(badge);
      reverseVideo(false);
      bold(false);

      // ── DATE & TIME ───────────────────────────────────────────────────
      center();
      addText(_formattedDate(data.placedAt));

      // ── DIVIDER ───────────────────────────────────────────────────────
      left();
      addText(_solidLine(lineWidth));

      // ── CUSTOMER NAME ─────────────────────────────────────────────────
      addWrapped('Name: ${_clean(data.userName)}');
      addText(_solidLine(lineWidth));

      // ── ITEMS HEADER ──────────────────────────────────────────────────
      addText(_itemHeader(is58mm));
      addText(_solidLine(lineWidth));

      // ── ITEM ROWS ─────────────────────────────────────────────────────
      final items = _extractItems(data);
      if (items.isEmpty) {
        addText('No items');
      } else {
        for (final item in items) {
          _itemRow(item, lineWidth, is58mm).forEach(addText);
        }
      }

      // ── DIVIDER ───────────────────────────────────────────────────────
      addText(_solidLine(lineWidth));

      // ── SUBTOTAL / DELIVERY FEE / TAX ─────────────────────────────────
      left();
      addText(_amountRow('Subtotal', _num(data.subtotal), lineWidth));
      addText(_amountRow('Delivery Fee', _num(data.deliveryFee), lineWidth));
      addText(_amountRow('Tax', _num(data.tax), lineWidth));

      // ── DASHED DIVIDER ────────────────────────────────────────────────
      addText(_dashedLine(lineWidth));

      // ── TOTAL (bold) ──────────────────────────────────────────────────
      bold(true);
      addText(_amountRow('Total', _num(data.total), lineWidth));
      bold(false);

      // ── DASHED DIVIDER ────────────────────────────────────────────────
      addText(_dashedLine(lineWidth));

      // ── PAYMENT ───────────────────────────────────────────────────────
      addText('Payment : ${_receiptPaymentLabel(data.paymentType)}');

      // ── DASHED DIVIDER ────────────────────────────────────────────────
      addText(_dashedLine(lineWidth));

      // ── DELIVERY NOTES ────────────────────────────────────────────────
      final note = data.customerNote?.toString().trim() ?? '';
      if (note.isNotEmpty) {
        addWrapped('Delivery Notes: $note');
      } else {
        addText('Delivery Notes: -');
      }

      // ── FINAL SOLID DIVIDER ───────────────────────────────────────────
      addText(_solidLine(lineWidth));

      // ── THANK YOU ─────────────────────────────────────────────────────
      center();
      addText('Thank you for choosing Saimpex!');
      addText('We appreciate your order');

      // ── FEED & CUT ────────────────────────────────────────────────────
      // 58 mm printers have no cutter: 4 lines clear the tear bar.
      final safeFeed = is58mm || feedLines < 4 ? 4 : feedLines;
      addBytes([0x1B, 0x64, safeFeed]);
      if (withCut && !is58mm) {
        addBytes(const [0x1D, 0x56, 0x00]); // GS V 0 : full cut
      }

      return bytes;
    }

    final bytes80 = buildForWidth(false);
    final bytes58 = buildForWidth(true);

    return EscPosReceiptBuildResult(
      bytes80mm: bytes80,
      bytes58mm: bytes58,
      preview: previewLines.join('\n'),
    );
  }

  // ── Logo → ESC/POS raster (GS v 0) ───────────────────────────────────────
  Future<List<int>> _buildLogoBytes(int targetWidth, int paperDots) async {
    try {
      final assetData = await rootBundle.load('lib/assets/images/logo.png');
      final pngBytes = assetData.buffer.asUint8List();

      img.Image? image = img.decodeImage(pngBytes);
      if (image == null) return [];

      image = _flattenAndCrop(image);

      // Resize maintaining aspect ratio
      final targetHeight = (image.height * targetWidth / image.width).round();
      image = img.copyResize(
        image,
        width: targetWidth,
        height: targetHeight,
        interpolation: img.Interpolation.average,
      );

      final w = image.width;
      final h = image.height;

      // Total bytes per row for the full paper width
      final totalBytesPerRow = (paperDots + 7) ~/ 8;
      // Left offset to center the logo
      final leftDotOffset = (paperDots - w) ~/ 2;
      final leftByteOffset = leftDotOffset ~/ 8;

      final rasterData = <int>[];
      for (int y = 0; y < h; y++) {
        final row = List<int>.filled(totalBytesPerRow, 0);
        for (int x = 0; x < w; x++) {
          final pixel = image.getPixel(x, y);
          // Compute luminance: dark pixel → print dot
          final lum = (pixel.r * 0.299 + pixel.g * 0.587 + pixel.b * 0.114);
          if (lum < 200) {
            // threshold to convert white background to blank
            final bytePos = leftByteOffset + (x ~/ 8);
            final bitPos = 7 - (x % 8);
            if (bytePos < totalBytesPerRow) {
              row[bytePos] |= (1 << bitPos);
            }
          }
        }
        rasterData.addAll(row);
      }

      // GS v 0 raster image command
      final xL = totalBytesPerRow & 0xFF;
      final xH = (totalBytesPerRow >> 8) & 0xFF;
      final yL = h & 0xFF;
      final yH = (h >> 8) & 0xFF;
      return [0x1D, 0x76, 0x30, 0x00, xL, xH, yL, yH, ...rasterData];
    } catch (_) {
      return []; // Skip logo gracefully if loading fails
    }
  }

  /// Puts the logo on white and trims the empty margin. Its transparent pixels
  /// are black underneath, so they used to print as a solid black square.
  img.Image _flattenAndCrop(img.Image source) {
    final flat = img.Image(width: source.width, height: source.height);
    var minX = source.width, minY = source.height, maxX = -1, maxY = -1;
    for (final p in source.convert(numChannels: 4)) {
      final a = p.a / 255;
      int onWhite(num c) => (c * a + 255 * (1 - a)).round();
      final r = onWhite(p.r), g = onWhite(p.g), b = onWhite(p.b);
      flat.setPixelRgb(p.x, p.y, r, g, b);
      if (r < 250 || g < 250 || b < 250) {
        if (p.x < minX) minX = p.x;
        if (p.x > maxX) maxX = p.x;
        if (p.y < minY) minY = p.y;
        if (p.y > maxY) maxY = p.y;
      }
    }
    if (maxX < 0) return flat;
    return img.copyCrop(
      flat,
      x: minX,
      y: minY,
      width: maxX - minX + 1,
      height: maxY - minY + 1,
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _orderTypeLabel(String? type) {
    if (type == null || type.trim().isEmpty) return 'Order';
    final t = type.toLowerCase();
    if (t.contains('delivery')) return 'Delivery';
    if (t.contains('pickup') || t.contains('take')) return 'Pickup';
    if (t.contains('basket')) return 'Basket Order';
    if (t.contains('dine') || t.contains('table')) return 'Dine In';
    // Capitalize first letter
    return type.trim()[0].toUpperCase() + type.trim().substring(1);
  }

  String _formattedDate(DateTime? value) {
    if (value == null) return '-';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = value.day.toString().padLeft(2, '0');
    final month = months[value.month - 1];
    final year = value.year;
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final min = value.minute.toString().padLeft(2, '0');
    final ampm = value.hour >= 12 ? 'PM' : 'AM';
    return '$day $month $year  |  $hour:$min $ampm';
  }

  static const Map<int, String> _paymentLabels = {
    PaymentType.cash: 'Cash on Delivery',
    PaymentType.online: 'Online Payment',
    PaymentType.wallet: 'SAIMPEX Wallet',
    PaymentType.payAfterDelivery: 'Pay After Delivery',
  };

  String _receiptPaymentLabel(String? value) =>
      _paymentLabels[paymentTypeCode(value)] ?? _clean(value);

  String _clean(String? value) {
    final v = value?.trim() ?? '';
    return v.isEmpty ? '-' : v;
  }

  String _num(String? value) {
    final n = double.tryParse((value ?? '').trim());
    return (n ?? 0).toStringAsFixed(2);
  }

  String _solidLine(int width) => '-' * width;

  String _dashedLine(int width) {
    // "- - - - -" pattern
    final sb = StringBuffer();
    int count = 0;
    while (count < width) {
      sb.write(count + 1 < width ? '- ' : '-');
      count += 2;
    }
    return sb.toString().substring(0, width);
  }

  /// Label left, amount right. The amount is never cut.
  String _amountRow(String label, String amount, int width) =>
      '$label${amount.padLeft(width - label.length)}';

  // Columns, Items | Qty | Amount: 18 + 5 + 9 = 32 and 28 + 8 + 12 = 48.
  static (int, int, int) _columns(bool is58mm) =>
      is58mm ? (18, 5, 9) : (28, 8, 12);

  String _itemHeader(bool is58mm) {
    final (name, qty, amount) = _columns(is58mm);
    return '${'Items'.padRight(name)}${'Qty'.padRight(qty)}'
        '${'Amount'.padLeft(amount)}';
  }

  /// A long name continues on the next lines under the name column.
  List<String> _itemRow(_ReceiptItem item, int width, bool is58mm) {
    final (nameWidth, qtyWidth, amountWidth) = _columns(is58mm);
    final qty = 'x ${item.qty}';
    if (qty.length >= qtyWidth || item.total.length >= amountWidth) {
      // Too wide for the columns: quantity and amount get their own line.
      return [
        ..._wrap(item.name, width),
        _amountRow(qty, item.total, width),
      ];
    }
    final names = _wrap(item.name, nameWidth - 1);
    return [
      '${names.first.padRight(nameWidth)}${qty.padRight(qtyWidth)}'
          '${item.total.padLeft(amountWidth)}',
      ...names.skip(1),
    ];
  }

  /// Splits [value] into lines of at most [width] characters, on words where
  /// possible. Always returns at least one line.
  List<String> _wrap(String value, int width) {
    final lines = <String>[];
    var line = '';
    // latin1Safe first: it can make the text longer ('…' becomes '...').
    for (var word in latin1Safe(value).trim().split(RegExp(r'\s+'))) {
      if (line.isNotEmpty && line.length + 1 + word.length <= width) {
        line = '$line $word';
        continue;
      }
      if (line.isNotEmpty) lines.add(line);
      while (word.length > width) {
        lines.add(word.substring(0, width));
        word = word.substring(width);
      }
      line = word;
    }
    if (line.isNotEmpty || lines.isEmpty) lines.add(line);
    return lines;
  }

  List<_ReceiptItem> _extractItems(Data data) {
    final items = <_ReceiptItem>[];

    for (final row in data.orderItems ?? <OrderItem>[]) {
      final qty = row.quantity ?? 1;
      final total = _num(row.price);
      final name =
          row.orderItem?.nameEn ??
          row.orderItem?.nameFr ??
          row.orderItem?.nameAr ??
          'Item';
      items.add(_ReceiptItem(name: name, qty: qty, total: total));
    }

    for (final row in data.basketOrders ?? <BasketOrder>[]) {
      final qty = row.basket?.quantity ?? 1;
      final unitPrice = double.tryParse(row.basket?.price ?? '0') ?? 0;
      final total = (unitPrice * qty).toStringAsFixed(2);
      final name =
          row.basket?.basketNameEn ??
          row.basket?.basketNameFr ??
          row.basket?.basketNameAr ??
          'Basket';
      items.add(_ReceiptItem(name: name, qty: qty, total: total));
    }

    return items;
  }
}

class _ReceiptItem {
  final String name;
  final int qty;
  final String total;

  const _ReceiptItem({
    required this.name,
    required this.qty,
    required this.total,
  });
}

/// The printer gets Latin-1 bytes; [latin1.encode] throws on anything else
/// (curly quotes, Arabic), which would fail the whole ticket. Common
/// punctuation is mapped, the rest becomes '?'.
String latin1Safe(String value) {
  const map = {
    '\u2018': "'", '\u2019': "'", '\u201C': '"', '\u201D': '"',
    '\u2013': '-', '\u2014': '-', '\u2026': '...',
  };
  final out = StringBuffer();
  for (final r in value.runes) {
    final c = String.fromCharCode(r);
    out.write(r <= 0xFF ? c : (map[c] ?? '?'));
  }
  return out.toString();
}
