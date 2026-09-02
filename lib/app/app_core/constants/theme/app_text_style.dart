import 'package:flutter/material.dart';

/// Single source of truth for the app's font stack.
///
/// Both families are bundled under `assets/fonts/` and declared in
/// `pubspec.yaml`, so nothing is fetched at runtime.
class AppTypography {
  const AppTypography._();

  static const String fontFamily = 'Inter';

  /// Inter carries no Devanagari glyphs. Without this fallback every Nepali
  /// (`ne`) string silently renders in whatever face the platform picks, which
  /// is why the fallback is declared once here and threaded through the theme.
  static const List<String> fontFamilyFallback = <String>['NotoSansDevanagari'];

  /// Stamps the app font stack onto [style].
  ///
  /// Only needed where a `TextStyle` cannot inherit from the ambient
  /// `DefaultTextStyle` — `ButtonStyle.textStyle` and `DefaultTextStyle`
  /// itself both replace rather than merge.
  static TextStyle apply(TextStyle style) => style.copyWith(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
  );
}
