package saimpex.vendor

import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.os.ParcelFileDescriptor
import java.io.File

/** Turns the backend's invoice PDF into dots for a thermal printer. */
object InvoiceRenderer {
    /** Greys darker than this print as a black dot (0 black, 255 white). */
    private const val BLACK_BELOW = 190

    /** Each page as black and white dots, [widthDots] wide, 8 dots per byte, 1 = black. */
    fun render(pdf: ByteArray, widthDots: Int, cacheDir: File): List<ByteArray> {
        // PdfRenderer reads only from a real file. It is the customer's invoice: always deleted.
        val file = File.createTempFile("invoice", ".pdf", cacheDir)
        try {
            file.writeBytes(pdf)
            ParcelFileDescriptor.open(file, ParcelFileDescriptor.MODE_READ_ONLY).use { fd ->
                PdfRenderer(fd).use { renderer ->
                    return (0 until renderer.pageCount).map { index ->
                        renderer.openPage(index).use { page -> pageToDots(page, widthDots) }
                    }
                }
            }
        } finally {
            file.delete()
        }
    }

    private fun pageToDots(page: PdfRenderer.Page, widthDots: Int): ByteArray {
        val height = maxOf(1, Math.round(page.height * widthDots / page.width.toFloat()))
        val bitmap = Bitmap.createBitmap(widthDots, height, Bitmap.Config.ARGB_8888)
        try {
            // The page is transparent until painted; unpainted dots would print black.
            bitmap.eraseColor(Color.WHITE)
            page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
            val rowBytes = (widthDots + 7) / 8
            val dots = ByteArray(rowBytes * height)
            val row = IntArray(widthDots)
            for (y in 0 until height) {
                bitmap.getPixels(row, 0, widthDots, 0, y, widthDots, 1)
                for (x in 0 until widthDots) {
                    val p = row[x]
                    val grey = (Color.red(p) * 299 + Color.green(p) * 587 + Color.blue(p) * 114) / 1000
                    if (grey < BLACK_BELOW) {
                        val i = y * rowBytes + x / 8
                        dots[i] = (dots[i].toInt() or (0x80 shr (x % 8))).toByte()
                    }
                }
            }
            return dots
        } finally {
            bitmap.recycle()
        }
    }
}
