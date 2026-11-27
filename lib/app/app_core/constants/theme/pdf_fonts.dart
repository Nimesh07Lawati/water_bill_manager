import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

/// Font setup for every generated PDF.
///
/// The `pdf` package renders with the 14 built-in PDF fonts (Helvetica and
/// friends) unless a theme says otherwise. That means receipts and reports do
/// not match the app, and — worse — Helvetica has no Devanagari glyphs, so any
/// Nepali name printed to a PDF comes out as empty boxes.
///
/// The fonts are parsed once at startup and cached, so the report builders can
/// stay synchronous.
class PdfFonts {
  const PdfFonts._();

  static pw.ThemeData? _theme;
  static Future<void>? _loading;

  /// Null only if [ensureLoaded] has not finished yet, in which case the `pdf`
  /// package falls back to its own defaults rather than failing to render.
  static pw.ThemeData? get theme => _theme;

  /// Idempotent — safe to call from `main()` and again before each export.
  ///
  /// A failed load is not cached. Holding on to the rejected future would mean
  /// one bad read at startup permanently broke PDF export for the rest of the
  /// session, even though the next call would have succeeded.
  static Future<void> ensureLoaded() {
    return _loading ??= _load().onError((error, stack) {
      _loading = null;
      Error.throwWithStackTrace(error!, stack);
    });
  }

  static Future<void> _load() async {
    Future<pw.Font> font(String asset) async =>
        pw.Font.ttf(await rootBundle.load(asset));

    final base = await font('assets/fonts/Inter-400.ttf');
    final bold = await font('assets/fonts/Inter-700.ttf');

    _theme = pw.ThemeData.withFont(
      base: base,
      bold: bold,
      // Glyph-level fallback only: the `pdf` package walks this list for
      // characters the primary font lacks and does not weight-match, so bold
      // Devanagari prints at regular weight. Latin bold is unaffected.
      fontFallback: [await font('assets/fonts/NotoSansDevanagari-400.ttf')],
    );
  }
}
