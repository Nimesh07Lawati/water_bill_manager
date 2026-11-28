// lib/app/app_core/services/receipt_raster.dart

import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:image/image.dart' as img;

/// Renders a receipt as a 1-bit-ready bitmap for an ESC/POS thermal printer.
///
/// Cheap 58 mm printers (the GOOJPRT PT-210 and its clones) print text from a
/// built-in character ROM that has no Devanagari glyphs at all, so a Nepali
/// consumer name sent as ESC/POS text comes back as blanks or garbage. Drawing
/// the whole receipt with Flutter's own text engine and shipping it as a raster
/// image sidesteps the ROM entirely: the bundled Inter and Noto Sans Devanagari
/// faces do the shaping, exactly as they do on screen and in the PDF.
///
/// The cost is bytes on the wire — a full receipt is ~30 KB versus a few
/// hundred for text — which is why [ThermalPrinterService] writes in chunks.
class ReceiptRaster {
  const ReceiptRaster._();

  /// Printable width of 58 mm paper at 203 dpi. The roll is 58 mm but the
  /// head only covers 48 mm, and 48 mm x 8 dots/mm = 384.
  ///
  /// Keeping this divisible by 8 matters: `Generator._toRasterFormat` has a
  /// broken padding path for widths that are not, which silently blanks the
  /// image.
  static const int widthDots = 384;

  /// Left/right margin in dots. The head can print edge to edge, but a couple
  /// of millimetres of white keeps text off the tear line.
  static const double _margin = 8;

  static const String _fontFamily = 'Inter';
  static const List<String> _fontFallback = <String>['NotoSansDevanagari'];

  /// Lays every row out, then paints them onto a white canvas tall enough to
  /// hold the result. Two passes are needed because paragraph height is only
  /// known after `layout`, and the canvas size has to be fixed up front.
  static Future<img.Image> render(List<ReceiptRow> rows) async {
    const contentWidth = widthDots - _margin * 2;

    final laid = rows.map((row) => _LaidOutRow(row, contentWidth)).toList();
    final totalHeight = laid.fold<double>(0, (sum, row) => sum + row.height);
    final heightDots = totalHeight.ceil();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Thermal paper is the "white"; anything we do not paint stays blank. The
    // fill is still required because `_toRasterFormat` inverts the whole
    // bitmap, and an untouched (transparent/black) background would come out
    // as a solid black receipt.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, widthDots.toDouble(), heightDots.toDouble()),
      Paint()..color = const Color(0xFFFFFFFF),
    );

    var dy = 0.0;
    for (final row in laid) {
      row.paint(canvas, dy);
      dy += row.height;
    }

    final picture = recorder.endRecording();
    final uiImage = await picture.toImage(widthDots, heightDots);
    try {
      final bytes = await uiImage.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      if (bytes == null) {
        throw StateError('Could not rasterise the receipt.');
      }
      return img.Image.fromBytes(
        width: widthDots,
        height: heightDots,
        bytes: bytes.buffer,
        numChannels: 4,
        order: img.ChannelOrder.rgba,
      );
    } finally {
      uiImage.dispose();
      picture.dispose();
    }
  }

  static ui.Paragraph _paragraph(
    String text, {
    required double maxWidth,
    required double size,
    required bool bold,
    required TextAlign align,
  }) {
    final weight = bold ? FontWeight.w700 : FontWeight.w400;
    final builder =
        ui.ParagraphBuilder(
            ui.ParagraphStyle(
              textAlign: align,
              fontFamily: _fontFamily,
              fontSize: size,
              fontWeight: weight,
            ),
          )
          ..pushStyle(
            ui.TextStyle(
              color: const Color(0xFF000000),
              fontFamily: _fontFamily,
              // Nepali names fall through to Noto here, the same way they do
              // via AppTypography.fontFamilyFallback on screen.
              fontFamilyFallback: _fontFallback,
              fontSize: size,
              fontWeight: weight,
              height: 1.25,
            ),
          )
          ..addText(text);

    return builder.build()..layout(ui.ParagraphConstraints(width: maxWidth));
  }
}

// ── Receipt content ───────────────────────────────────────────────────────────

/// Default body size. 22 dots ≈ 2.7 mm, close to the printer's own Font A.
const double kReceiptBodySize = 22;

/// One element of a receipt, in print order.
sealed class ReceiptRow {
  const ReceiptRow();
}

/// A single run of text across the full width.
class ReceiptText extends ReceiptRow {
  const ReceiptText(
    this.text, {
    this.size = kReceiptBodySize,
    this.bold = false,
    this.align = TextAlign.center,
  });

  final String text;
  final double size;
  final bool bold;
  final TextAlign align;
}

/// A label on the left with its value pushed to the right edge.
class ReceiptPair extends ReceiptRow {
  const ReceiptPair(
    this.label,
    this.value, {
    this.size = kReceiptBodySize,
    this.bold = false,
  });

  final String label;
  final String value;
  final double size;

  /// Bolds the value only — the label stays regular so the number is what the
  /// eye lands on.
  final bool bold;
}

/// A horizontal rule. Thin lines survive the thermal head poorly, so this is
/// deliberately 2 dots thick.
class ReceiptDivider extends ReceiptRow {
  const ReceiptDivider();
}

/// A bitmap printed at its own size, centred — a household QR, say.
///
/// Takes a decoded [ui.Image] rather than bytes because layout is
/// synchronous: the caller decodes once, before building the rows.
///
/// [widthDots] is clamped to the printable width. A QR wants to land on a
/// whole number of printer dots per module, so prefer a size that divides
/// evenly — a scaled, resampled QR is what makes a sticker refuse to scan.
class ReceiptImage extends ReceiptRow {
  const ReceiptImage(this.image, {this.widthDots = 240});

  final ui.Image image;
  final double widthDots;
}

/// Blank vertical space, in dots.
class ReceiptGap extends ReceiptRow {
  const ReceiptGap([this.height = 10]);
  final double height;
}

// ── Layout ────────────────────────────────────────────────────────────────────

/// A row that has been measured and knows how to paint itself at a given y.
class _LaidOutRow {
  _LaidOutRow(this.row, this.contentWidth) {
    switch (row) {
      case ReceiptText(:final text, :final size, :final bold, :final align):
        _primary = ReceiptRaster._paragraph(
          text,
          maxWidth: contentWidth,
          size: size,
          bold: bold,
          align: align,
        );
        height = _primary!.height;

      case ReceiptPair(:final label, :final value, :final size, :final bold):
        // The value column gets the larger half: amounts and bill numbers run
        // longer than the labels in front of them.
        _primaryWidth = contentWidth * 0.46;
        _secondaryWidth = contentWidth - _primaryWidth;
        _primary = ReceiptRaster._paragraph(
          label,
          maxWidth: _primaryWidth,
          size: size,
          bold: false,
          align: TextAlign.left,
        );
        _secondary = ReceiptRaster._paragraph(
          value,
          maxWidth: _secondaryWidth,
          size: size,
          bold: bold,
          align: TextAlign.right,
        );
        height = _primary!.height > _secondary!.height
            ? _primary!.height
            : _secondary!.height;

      case ReceiptImage(:final image, widthDots: final target):
        _imageWidth = target > contentWidth ? contentWidth : target;
        // Square or not, keep the aspect ratio: a stretched QR is a dead QR.
        _imageHeight = _imageWidth * image.height / image.width;
        height = _imageHeight;

      case ReceiptDivider():
        height = _dividerThickness + _dividerPadding * 2;

      case ReceiptGap(height: final gap):
        height = gap;
    }
  }

  static const double _dividerThickness = 2;
  static const double _dividerPadding = 6;

  final ReceiptRow row;
  final double contentWidth;

  late final double height;
  ui.Paragraph? _primary;
  ui.Paragraph? _secondary;
  double _primaryWidth = 0;
  double _secondaryWidth = 0;
  double _imageWidth = 0;
  double _imageHeight = 0;

  void paint(Canvas canvas, double dy) {
    const left = ReceiptRaster._margin;

    switch (row) {
      case ReceiptText():
        canvas.drawParagraph(_primary!, Offset(left, dy));

      case ReceiptPair():
        canvas.drawParagraph(_primary!, Offset(left, dy));
        canvas.drawParagraph(_secondary!, Offset(left + _primaryWidth, dy));

      case ReceiptImage(:final image):
        final dx = left + (contentWidth - _imageWidth) / 2;
        canvas.drawImageRect(
          image,
          Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
          Rect.fromLTWH(dx, dy, _imageWidth, _imageHeight),
          // No smoothing: a thermal head prints one bit per dot, and an
          // interpolated edge turns into grey mush the scanner cannot read.
          Paint()..filterQuality = FilterQuality.none,
        );

      case ReceiptDivider():
        canvas.drawRect(
          Rect.fromLTWH(
            left,
            dy + _dividerPadding,
            contentWidth,
            _dividerThickness,
          ),
          Paint()..color = const Color(0xFF000000),
        );

      case ReceiptGap():
        break;
    }
  }
}
