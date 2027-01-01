import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/model/OrderDetailsModel.dart';
import 'package:saimpex_vendor/utils/printing/bluetooth_escpos_printer.dart';
import 'package:saimpex_vendor/utils/printing/esc_pos_receipt_builder.dart';

/// What the printer gets, split into text lines and the logo image.
class _Ticket {
  final lines = <String>[];
  int logoWidthBytes = 0;
  int logoHeight = 0;
  List<int> logo = const [];

  _Ticket(List<int> b) {
    var line = '';
    for (var i = 0; i < b.length;) {
      if (b[i] == 0x1B) {
        i += b[i + 1] == 0x40 ? 2 : 3; // ESC @ | ESC a/E/d n
      } else if (b[i] == 0x1D && b[i + 1] == 0x76) {
        logoWidthBytes = b[i + 4] + b[i + 5] * 256;
        logoHeight = b[i + 6] + b[i + 7] * 256;
        final end = i + 8 + logoWidthBytes * logoHeight;
        logo = b.sublist(i + 8, end);
        i = end;
      } else if (b[i] == 0x1D) {
        i += 3; // GS !/B/V n
      } else {
        if (b[i] == 0x0A) {
          lines.add(line);
          line = '';
        } else {
          line += String.fromCharCode(b[i]);
        }
        i++;
      }
    }
  }
}

OrderItem _item(String name, String price, [int qty = 1]) => OrderItem(
  orderItem: OrderItemClass(nameEn: name),
  quantity: qty,
  price: price,
);

Data _order(List<OrderItem> items) => Data(
  orderCode: 'ORD-001997',
  type: 'normal',
  placedAt: DateTime(2026, 12, 31, 13, 32),
  userName: 'sim',
  paymentType: '1',
  subtotal: '2470.00',
  deliveryFee: '100.00',
  tax: '0.00',
  total: '2570.00',
  orderItems: items,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The client's receipt ORD-001997, which came out long and misaligned.
  final order = _order([
    _item('BAGUETTE VIANDE', '50'),
    _item('BROCHETTE DE POULET', '90'),
    _item('Chicken croquettes', '400'),
    _item('Crispy chicken', '400'),
    _item('Grilled chicken', '350'),
    _item('Grilled chicken supreme', '350'),
    _item('MACARONI', '250'),
    _item('Roast chicken', '300'),
    _item('Poisson grille', '280'),
  ]);

  test('58 mm ticket fits 32 columns with full names and amounts', () async {
    final t = _Ticket((await EscPosReceiptBuilder().buildReceipt(order)).bytes58mm);
    expect(t.lines.every((l) => l.length <= 32), isTrue, reason: t.lines.join('\n'));
    expect(t.lines, contains('BAGUETTE VIANDE   x 1      50.00'));
    final i = t.lines.indexOf('Grilled chicken   x 1     350.00', 
        t.lines.indexOf('Grilled chicken   x 1     350.00') + 1);
    expect(t.lines[i + 1], 'supreme');
    expect(t.lines, contains('Total                    2570.00'));
    // The same order took about 81 lines on the client's paper.
    expect(t.lines.length, lessThan(35));
  });

  test('80 mm ticket fits 48 columns', () async {
    final t = _Ticket(
      (await EscPosReceiptBuilder().buildReceipt(
        order,
        vendorName: 'Restaurant Chez Mohamed Lemine Nouakchott',
      )).bytes80mm,
    );
    expect(t.lines.every((l) => l.length <= 48), isTrue);
    expect(t.lines.take(4), contains('Restaurant Chez Mohamed')); // double width
  });

  test('a large amount or quantity is never cut', () async {
    final t = _Ticket(
      (await EscPosReceiptBuilder().buildReceipt(
        _order([_item('Catering', '1234567.00', 1000)]),
      )).bytes58mm,
    );
    expect(t.lines, contains('x 1000                1234567.00'));
    expect(t.lines.every((l) => l.length <= 32), isTrue);
  });

  test('logo prints centred on white, not as a black square', () async {
    final result = await EscPosReceiptBuilder().buildReceipt(order);
    for (final (bytes, paperBytes) in [
      (result.bytes58mm, 48),
      (result.bytes80mm, 72),
    ]) {
      final t = _Ticket(bytes);
      expect(t.logoWidthBytes, paperBytes);
      var black = 0, minX = paperBytes * 8, maxX = 0;
      for (var n = 0; n < t.logo.length * 8; n++) {
        if (t.logo[n ~/ 8] & (0x80 >> (n % 8)) == 0) continue;
        black++;
        final x = n % (paperBytes * 8);
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
      }
      final area = (maxX - minX + 1) * t.logoHeight;
      expect(black / area, inExclusiveRange(0.05, 0.6));
      expect((minX + maxX) / 2, closeTo(paperBytes * 4, 8));
    }
  });

  test('test page names the paper size and fills its width once', () {
    for (final (mm, dashes) in [(58, 32), (80, 48)]) {
      final t = _Ticket(
        BluetoothEscPosPrinter.buildTestPageBytes(
          title: 'Printer test',
          printerLabel: 'Automatic',
          paperMm: mm,
        ),
      );
      expect(t.lines, containsAll(['$mm mm', '-' * dashes]));
    }
  });
}
