import 'dart:typed_data';

import 'package:saimpex_vendor/configs/ApiConfigs.dart';
import 'package:saimpex_vendor/configs/Dioclient.dart';
import 'package:saimpex_vendor/generated/l10n.dart';
import 'package:saimpex_vendor/utils/printing/bluetooth_escpos_printer.dart';
import 'package:saimpex_vendor/utils/utils.dart';

/// What to tell the vendor when a print fails: the server or connection problem
/// ([DioClient] throws it as text in the app's language), else the printer one.
String printErrorText(Object error) =>
    error is String && error != kUnauthorizedError
    ? error
    : S.current.printFailed;

/// Prints an order's invoice. The invoice is the PDF the backend makes
/// (`orderInvoice`, the same Blade template as the vendor web panel), so its
/// design and fields change on the server, without a new app build.
class OrderPrintService {
  OrderPrintService({
    BluetoothEscPosPrinter? printer,
    Future<Uint8List> Function(String orderId, int paperMm)? fetchInvoice,
  }) : _printer = printer ?? BluetoothEscPosPrinter(),
       _fetchInvoice = fetchInvoice ?? _download;

  final BluetoothEscPosPrinter _printer;
  final Future<Uint8List> Function(String orderId, int paperMm) _fetchInvoice;

  Future<void> printOrder({required String orderId}) async {
    final address = await _resolvePrinterAddressOrNull();
    final papers = await _printer.paperSizes();
    final pdfs = await Future.wait(
      papers.map((mm) => _fetchInvoice(orderId, mm)),
    );
    await _printer.printPdfs(
      printerAddress: address,
      pdfs: Map.fromIterables(papers, pdfs),
    );
  }

  static Future<Uint8List> _download(String orderId, int paperMm) async {
    final bytes = await DioClient().getBytes(
      ApiEndPoints.orderInvoice,
      query: {'order_id': orderId, 'paper': paperMm},
    );
    if (!isPdf(bytes)) throw Exception('The server did not send an invoice PDF');
    return bytes;
  }

  /// A PDF starts with "%PDF"; an error page or JSON must not reach the printer.
  static bool isPdf(List<int> bytes) =>
      bytes.length > 4 &&
      bytes[0] == 0x25 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x44 &&
      bytes[3] == 0x46;

  Future<String?> _resolvePrinterAddressOrNull() async {
    for (final key in const [
      'printerAddress',
      'printerMacAddress',
      'bluetoothPrinterAddress',
    ]) {
      final value = (await getSavedObject(key))?.toString().trim() ?? '';
      if (value.isNotEmpty && value.toLowerCase() != 'null') return value;
    }
    return null;
  }
}
