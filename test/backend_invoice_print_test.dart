import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/printing/bluetooth_escpos_printer.dart';
import 'package:saimpex_vendor/utils/printing/order_print_service.dart';
import 'package:saimpex_vendor/utils/printing/raster_receipt.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakePrinter extends BluetoothEscPosPrinter {
  Map<int, Uint8List>? printed;
  String? address;

  @override
  Future<void> printPdfs({
    String? printerAddress,
    required Map<int, Uint8List> pdfs,
  }) async {
    address = printerAddress;
    printed = pdfs;
  }
}

class _FakeServer implements HttpClientAdapter {
  _FakeServer({this.status = 200, this.body = const [0x25, 0x50, 0x44, 0x46, 0xFF]});

  final int status;
  final List<int> body;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromBytes(body, status);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  RasterPage page(int width, int rows) => RasterPage(
    widthDots: width,
    bits: Uint8List.fromList(
      List.generate(width ~/ 8 * rows, (i) => i * 7 & 0xFF),
    ),
  );

  /// Reads the GS v 0 commands back: (bytes per row, rows) and the image data.
  (List<(int, int)>, List<int>, List<int>) parse(Uint8List b) {
    final bands = <(int, int)>[];
    final data = <int>[];
    var i = 2;
    while (b[i] == 0x1D && b[i + 1] == 0x76) {
      final row = b[i + 4] | b[i + 5] << 8, rows = b[i + 6] | b[i + 7] << 8;
      bands.add((row, rows));
      data.addAll(b.sublist(i + 8, i + 8 + row * rows));
      i += 8 + row * rows;
    }
    return (bands, data, b.sublist(i));
  }

  test('58 mm: short full-width bands, nothing lost, feed without a cut', () {
    final p = page(384, 300);
    final (bands, data, end) = parse(buildRasterReceipt([p], paperMm: 58));
    expect(bands, [(48, 128), (48, 128), (48, 44)]);
    expect(data, p.bits);
    expect(end, [0x1B, 0x64, 4]);
  });

  test('80 mm: every page is printed, then one feed and cut', () {
    final a = page(576, 128), b = page(576, 1);
    final (bands, data, end) = parse(buildRasterReceipt([a, b], paperMm: 80));
    expect(bands, [(72, 128), (72, 1)]);
    expect(data, [...a.bits, ...b.bits]);
    expect(end, [0x1B, 0x64, 6, 0x1D, 0x56, 0]);
  });

  test('the PDF is rendered at the paper width', () async {
    const channel = MethodChannel('saimpex.vendor/escpos_printer');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    Map? sent;
    messenger.setMockMethodCallHandler(channel, (call) async {
      sent = call.arguments as Map;
      return [Uint8List(48 * 10)];
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final pages = await BluetoothEscPosPrinter.renderPdf(Uint8List(5), 58);
    expect(sent!['widthDots'], 384);
    expect(pages.single.height, 10);
  });

  for (final (saved, papers) in [
    ('58', [58]),
    ('80', [80]),
    ('', [58, 80]),
  ]) {
    test('paper "$saved" asks the server for $papers', () async {
      SharedPreferences.setMockInitialValues({
        kPrinterPaperPref: json.encode(saved),
        'printerAddress': json.encode('AA:BB:CC:DD:EE:FF'),
      });
      final asked = <(String, int)>[];
      final printer = _FakePrinter();
      await OrderPrintService(
        printer: printer,
        fetchInvoice: (id, mm) async {
          asked.add((id, mm));
          return Uint8List.fromList([mm]);
        },
      ).printOrder(orderId: '1997');
      expect(asked, [for (final mm in papers) ('1997', mm)]);
      // Each paper gets the PDF made for it.
      expect(printer.printed, {
        for (final mm in papers) mm: [mm],
      });
      expect(printer.address, 'AA:BB:CC:DD:EE:FF');
    });
  }

  test('a failed download prints nothing', () async {
    SharedPreferences.setMockInitialValues({});
    final printer = _FakePrinter();
    await expectLater(
      OrderPrintService(
        printer: printer,
        fetchInvoice: (_, _) async => throw 'No internet',
      ).printOrder(orderId: '1'),
      throwsA('No internet'),
    );
    expect(printer.printed, isNull);
  });

  test('downloads raw bytes and keeps asking for JSON errors', () async {
    SharedPreferences.setMockInitialValues({});
    final server = _FakeServer();
    DioClient().dio.httpClientAdapter = server;
    final bytes = await DioClient().getBytes(
      'orderInvoice',
      query: {'order_id': '7', 'paper': 58},
    );
    expect(bytes, [0x25, 0x50, 0x44, 0x46, 0xFF]);
    expect(server.request!.uri.path, endsWith('/vendorapp/orderInvoice'));
    expect(server.request!.uri.queryParameters, {'order_id': '7', 'paper': '58'});
    expect(server.request!.headers['Accept'], 'application/json');
  });

  testWidgets('a server error is readable text', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await S.load(const Locale('en'));
    DioClient().dio.httpClientAdapter = _FakeServer(
      status: 404,
      body: utf8.encode('{"status":false,"message":"Order not found"}'),
    );
    Object? error;
    await tester.runAsync(() async {
      try {
        await DioClient().getBytes('orderInvoice');
      } catch (e) {
        error = e;
      }
    });
    expect(error, isA<String>());
    final text = printErrorText(error!);
    debugPrint('404 shows: $text');
    expect(text, isNotEmpty);
    expect(text, isNot(contains('Exception')));
    expect(printErrorText(Exception('x')), S.current.printFailed);
  });

  test('only a PDF is accepted from the server', () {
    expect(OrderPrintService.isPdf('%PDF-1.7'.codeUnits), isTrue);
    expect(OrderPrintService.isPdf('{"status":false}'.codeUnits), isFalse);
    expect(OrderPrintService.isPdf(const []), isFalse);
  });

  test('a server problem is shown as itself, not as a printer problem', () {
    expect(printErrorText('No internet'), 'No internet');
  });

  test('test page names the paper size and fills its width once', () {
    for (final (mm, columns) in [(58, 32), (80, 48)]) {
      final text = String.fromCharCodes(
        BluetoothEscPosPrinter.buildTestPageBytes(
          title: 'Test',
          printerLabel: 'InnerPrinter',
          paperMm: mm,
        ),
      );
      expect(text, contains('$mm mm\n${'-' * columns}\n'));
    }
  });
}
