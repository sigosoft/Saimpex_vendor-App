import 'dart:typed_data';

/// One page of the invoice as printer dots: 1 bit per dot, 1 = black, rows
/// padded to whole bytes.
class RasterPage {
  const RasterPage({required this.widthDots, required this.bits});

  final int widthDots;
  final Uint8List bits;

  int get bytesPerRow => (widthDots + 7) ~/ 8;
  int get height => bits.length ~/ bytesPerRow;
}

/// Dots across the printable width of 58 mm and 80 mm paper (203 dpi).
int paperDots(int paperMm) => paperMm == 58 ? 384 : 576;

/// Rows per image command: cheap printers have a small buffer and print
/// garbage when a whole receipt comes as one image.
const int kRasterBandRows = 128;

/// ESC/POS commands that print [pages], feed the paper and cut it.
Uint8List buildRasterReceipt(List<RasterPage> pages, {required int paperMm}) {
  final out = BytesBuilder();
  out.add(const [0x1B, 0x40]); // init
  for (final page in pages) {
    final row = page.bytesPerRow;
    for (var y = 0; y < page.height; y += kRasterBandRows) {
      final rows = (page.height - y).clamp(0, kRasterBandRows);
      // GS v 0: raster image, width in bytes and height in rows.
      out.add([0x1D, 0x76, 0x30, 0x00, row & 0xFF, row >> 8, rows & 0xFF, rows >> 8]);
      out.add(Uint8List.sublistView(page.bits, y * row, (y + rows) * row));
    }
  }
  if (paperMm == 58) {
    out.add(const [0x1B, 0x64, 0x04]); // no cutter: clear the tear bar
  } else {
    out.add(const [0x1B, 0x64, 0x06, 0x1D, 0x56, 0x00]); // feed, full cut
  }
  return out.toBytes();
}
