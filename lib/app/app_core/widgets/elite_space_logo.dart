import 'package:flutter/material.dart';

/// The Elite Space Nepal mark, drawn as vectors rather than shipped as a
/// raster asset.
///
/// Always a round coin. A squircle variant existed alongside it for a while;
/// every slot that uses the mark — header, splash, login hero, and the bill
/// and payment tiles — settled on the circle, so the branch is gone.
///
/// Why a painter and not a PNG: this sits in the dashboard header at 32px
/// but is also wanted on splash/about screens at 100px+, and a single
/// bitmap cannot serve both without either blurring or bloating the
/// bundle with @2x/@3x variants. It also keeps the brand colours in Dart
/// where they can be read and reused, instead of baked into pixels.
///
/// Colours are sampled from the badge printed at the centre of the
/// household QR stickers, so the app matches what is already glued to the
/// meters in the field.
class EliteSpaceLogo extends StatelessWidget {
  const EliteSpaceLogo({super.key, this.size = 32});

  /// Diameter of the badge. The mark is designed on a 100×100 grid and
  /// scaled, so any size renders at full crispness — and the monogram reaches
  /// only ~37 units from centre, so it clears the r=50 circle with room to
  /// spare at every size.
  final double size;

  /// Deep navy from the printed badge (#003153) and the lighter tone the
  /// gradient runs from.
  static const Color navy = Color(0xFF003153);
  static const Color navyLight = Color(0xFF0A4A78);
  static const Color navyDark = Color(0xFF00223B);

  /// The gold of the "Elite" wordmark, plus the highlight/shadow stops
  /// that give the flat letterform a little depth.
  static const Color gold = Color(0xFFC9A227);
  static const Color goldLight = Color(0xFFE8CC74);
  static const Color goldDark = Color(0xFFA8821E);

  @override
  Widget build(BuildContext context) {
    // The letterform is drawn, not text, so the brand name has to be
    // spelled out for screen readers.
    return Semantics(
      label: 'Elite Space Nepal',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: const CustomPaint(painter: _EliteSpaceLogoPainter()),
      ),
    );
  }
}

class _EliteSpaceLogoPainter extends CustomPainter {
  const _EliteSpaceLogoPainter();

  /// The mark is authored on a 100×100 grid; every coordinate below is in
  /// that space and scaled to the real canvas in [paint].
  static const double _grid = 100;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / _grid;
    canvas.save();
    canvas.scale(scale);

    const box = Rect.fromLTWH(0, 0, _grid, _grid);

    // ── Badge ──────────────────────────────────────────────────────
    final badgePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [EliteSpaceLogo.navyLight, EliteSpaceLogo.navyDark],
      ).createShader(box);

    canvas.drawCircle(box.center, _grid / 2, badgePaint);

    // ── E monogram ─────────────────────────────────────────────────
    // Bars are rounded rects rather than a stroked glyph so the mark
    // stays identical across platforms — no font dependency, and no
    // hinting differences at 32px.
    const mark = Rect.fromLTWH(27, 24, 49, 52);
    final goldPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [EliteSpaceLogo.goldLight, EliteSpaceLogo.goldDark],
      ).createShader(mark);

    const r = Radius.circular(5.5);
    void bar(double l, double t, double w, double h) => canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(l, t, w, h), r),
      goldPaint,
    );

    bar(27, 24, 12, 52); // spine
    bar(31, 24, 45, 12); // top arm
    bar(31, 44, 32, 12); // middle arm — shorter, the classic E rhythm
    bar(31, 64, 45, 12); // bottom arm

    canvas.restore();
  }

  // Nothing to vary: the mark is fixed geometry, and size is handled by the
  // canvas scale rather than by repainting.
  @override
  bool shouldRepaint(covariant _EliteSpaceLogoPainter oldDelegate) => false;
}
