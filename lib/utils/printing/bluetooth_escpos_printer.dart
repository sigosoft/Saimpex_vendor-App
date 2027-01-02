import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:saimpex_vendor/utils/printing/raster_receipt.dart';
import 'package:saimpex_vendor/utils/utils.dart';

/// Paper width chosen in Settings → Printer: '58', '80', or empty = automatic
/// (by the printer's name, 80 mm when the name is unknown).
const String kPrinterPaperPref = 'printerPaperMm';

class BluetoothEscPosPrinter {
  static const MethodChannel _channel = MethodChannel(
    'saimpex.vendor/escpos_printer',
  );

  /// Paper sizes to prepare a print for: the chosen one, or both when it is
  /// automatic, because the size is known only once the printer is connected.
  Future<List<int>> paperSizes() async {
    final paper = (await getSavedObject(kPrinterPaperPref))?.toString();
    return switch (paper) {
      '58' => const [58],
      '80' => const [80],
      _ => const [58, 80],
    };
  }

  /// Prints PDFs made for each of [paperSizes] (paper in mm → PDF).
  Future<void> printPdfs({
    String? printerAddress,
    required Map<int, Uint8List> pdfs,
  }) async {
    if (!Platform.isAndroid) {
      throw Exception('Bluetooth ESC/POS printing is currently Android-only');
    }
    final bytes = <int, Uint8List>{};
    for (final MapEntry(key: mm, value: pdf) in pdfs.entries) {
      bytes[mm] = buildRasterReceipt(await renderPdf(pdf, mm), paperMm: mm);
    }
    await printBytes(
      printerAddress: printerAddress,
      bytes80mm: bytes[80] ?? bytes[58] ?? const [],
      bytes58mm: bytes[58] ?? bytes[80] ?? const [],
    );
  }

  /// The pages of [pdf] as black and white dots, as wide as the paper.
  @visibleForTesting
  static Future<List<RasterPage>> renderPdf(Uint8List pdf, int paperMm) async {
    final width = paperDots(paperMm);
    final pages = await _channel.invokeListMethod<Uint8List>('renderPdf', {
      'pdf': pdf,
      'widthDots': width,
    });
    if (pages == null || pages.isEmpty) throw Exception('Empty invoice');
    return [for (final bits in pages) RasterPage(widthDots: width, bits: bits)];
  }

  Future<void> printBytes({
    String? printerAddress,
    required List<int> bytes80mm,
    required List<int> bytes58mm,
  }) async {
    if (!Platform.isAndroid) {
      throw Exception('Bluetooth ESC/POS printing is currently Android-only');
    }
    if (bytes80mm.isEmpty || bytes58mm.isEmpty) {
      throw Exception('Nothing to print');
    }
    await _ensureBluetoothPermissions();

    // A chosen paper size wins over the native guess from the printer's name.
    final paper = (await getSavedObject(kPrinterPaperPref))?.toString();

    await _channel.invokeMethod('printEscPos', <String, dynamic>{
      'address': printerAddress?.trim(),
      'bytes80mm': Uint8List.fromList(
        paper == '58' ? bytes58mm : bytes80mm,
      ),
      'bytes58mm': Uint8List.fromList(
        paper == '80' ? bytes80mm : bytes58mm,
      ),
    });
  }

  /// Paired Bluetooth devices, for the printer picker. Android only.
  Future<List<PairedPrinter>> listPairedPrinters() async {
    if (!Platform.isAndroid) return const [];
    await _ensureBluetoothPermissions();
    final raw = await _channel.invokeListMethod<Map>('listPairedPrinters');
    return (raw ?? const [])
        .map(
          (m) => PairedPrinter(
            name: m['name']?.toString() ?? '',
            address: m['address']?.toString() ?? '',
          ),
        )
        .where((p) => p.address.isNotEmpty)
        .toList();
  }

  /// Short ticket to check the chosen printer. It names the paper size used;
  /// its dashed line fills the paper exactly once when the size is right.
  Future<void> printTestPage({
    String? printerAddress,
    required String title,
    required String printerLabel,
  }) {
    List<int> page(int paperMm) => buildTestPageBytes(
      title: title,
      printerLabel: printerLabel,
      paperMm: paperMm,
    );
    return printBytes(
      printerAddress: printerAddress,
      bytes80mm: page(80),
      bytes58mm: page(58),
    );
  }

  /// ESC/POS bytes for [printTestPage]. Non-ASCII is replaced, since the
  /// printer runs in its default code page.
  static List<int> buildTestPageBytes({
    required String title,
    required String printerLabel,
    int paperMm = 80,
  }) {
    List<int> text(String s) =>
        s.codeUnits.map((c) => c < 128 ? c : 0x3F).toList();
    return [
      0x1B, 0x40, // init
      0x1B, 0x61, 0x01, // center
      0x1D, 0x21, 0x11, // double size
      ...text('SAIMPEX'), 0x0A,
      0x1D, 0x21, 0x00, // normal size
      ...text(title), 0x0A,
      ...text(printerLabel), 0x0A,
      ...text('$paperMm mm'), 0x0A,
      ...text('-' * (paperMm == 58 ? 32 : 48)), 0x0A,
      0x1B, 0x64, 0x05, // feed 5 lines
      0x1D, 0x56, 0x42, 0x00, // partial cut (ignored by printers without a cutter)
    ];
  }

  Future<void> _ensureBluetoothPermissions() async {
    final connect = await Permission.bluetoothConnect.request();
    if (!connect.isGranted) {
      throw Exception('Bluetooth connect permission denied');
    }

    final scan = await Permission.bluetoothScan.request();
    if (!scan.isGranted && !scan.isLimited) {
      // Some devices may not require scan for paired-device connect.
      // Keep this non-fatal only when connect is granted.
      return;
    }
  }
}

class PairedPrinter {
  const PairedPrinter({required this.name, required this.address});

  final String name;
  final String address;
}
