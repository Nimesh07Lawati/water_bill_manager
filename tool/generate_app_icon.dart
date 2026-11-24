// tool/generate_app_icon.dart
//
// Builds the launcher-icon assets from assets/app_icons/water-tap.png.
//
//   dart run tool/generate_app_icon.dart
//
// The source art is a full-bleed tap on transparency. Handed to
// flutter_launcher_icons as-is it looked wrong in two ways: Android's adaptive
// mask crops the outer third, which cut off the handle and the drip, and the
// white background it was paired with read as a blank tile among other icons.
//
// So the art is trimmed to its own bounds and re-inset here: into the central
// 62% for the adaptive foreground, which is what survives the mask, and onto
// the brand navy for the flat iOS/legacy icon, which must be opaque.

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// EliteSpaceLogo.navy — the same deep blue as the mark on the splash and
/// login screens, so the launcher icon belongs to the same family.
final _background = img.ColorRgb8(0x00, 0x31, 0x53);

const _canvas = 1024;

/// Share of the square the artwork occupies.
///
/// Do not confuse this with the adaptive safe zone. flutter_launcher_icons
/// writes an `<inset android:inset="16%">` around the foreground itself, and
/// Android then shows only the central 66% of the layer — so the art is
/// already inset twice before this scale applies. 0.70 here lands the tap at
/// roughly 72% of the visible circle, which is where a single-subject icon
/// wants to sit. Pre-insetting to the safe zone as well left it a stamp in
/// the middle of an empty tile.
const _adaptiveScale = 0.70;
const _flatScale = 0.72;

void main() {
  final src = img.decodePng(
    File('assets/app_icons/water-tap.png').readAsBytesSync(),
  )!;
  final content = _trim(src);

  File('assets/app_icons/water-tap-foreground.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(_compose(content, _adaptiveScale)));

  File('assets/app_icons/water-tap-icon.png').writeAsBytesSync(
    img.encodePng(_compose(content, _flatScale, background: _background)),
  );

  stdout.writeln('Wrote water-tap-foreground.png and water-tap-icon.png');
  stdout.writeln('Now run: dart run flutter_launcher_icons');
}

/// Crops away the transparent (and near-white) border so scaling is driven by
/// the artwork, not by whatever margin the source happened to carry.
img.Image _trim(img.Image src) {
  var minX = src.width, minY = src.height, maxX = 0, maxY = 0;

  for (var y = 0; y < src.height; y++) {
    for (var x = 0; x < src.width; x++) {
      final px = src.getPixel(x, y);
      final isBackground =
          px.a < 16 || (px.r > 244 && px.g > 244 && px.b > 244);
      if (isBackground) continue;
      if (x < minX) minX = x;
      if (y < minY) minY = y;
      if (x > maxX) maxX = x;
      if (y > maxY) maxY = y;
    }
  }

  return img.copyCrop(
    src,
    x: minX,
    y: minY,
    width: maxX - minX + 1,
    height: maxY - minY + 1,
  );
}

/// Centres [content] on a square canvas, scaled to [scale] of its side.
/// A null [background] leaves the canvas transparent.
img.Image _compose(img.Image content, double scale, {img.Color? background}) {
  final out = img.Image(width: _canvas, height: _canvas, numChannels: 4);
  if (background != null) img.fill(out, color: background);

  final longest = math.max(content.width, content.height);
  final target = (_canvas * scale).round();
  final width = (content.width * target / longest).round();
  final height = (content.height * target / longest).round();

  img.compositeImage(
    out,
    img.copyResize(
      content,
      width: width,
      height: height,
      interpolation: img.Interpolation.cubic,
    ),
    dstX: (_canvas - width) ~/ 2,
    dstY: (_canvas - height) ~/ 2,
  );

  return out;
}
