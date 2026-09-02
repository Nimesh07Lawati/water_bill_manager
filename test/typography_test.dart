// Guards the app font stack.
//
// The failure mode these cover is silent: a `TextStyle` that cannot inherit
// from the ambient `DefaultTextStyle` renders in the platform default face and
// nothing warns you. `ButtonStyle.textStyle` and `DefaultTextStyle` both
// replace rather than merge, which is how the buttons and the bottom nav
// labels drifted off Inter in the first place.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_text_style.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_theme.dart';
import 'package:water_bill_manager/app/app_core/widgets/app_button.dart';

void main() {
  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    test('$name theme applies the font stack to every text style', () {
      final styles = <String, TextStyle?>{
        'displayLarge': theme.textTheme.displayLarge,
        'titleLarge': theme.textTheme.titleLarge,
        'bodyMedium': theme.textTheme.bodyMedium,
        'labelLarge': theme.textTheme.labelLarge,
        'labelSmall': theme.textTheme.labelSmall,
        // primaryTextTheme used to be left on the Material default.
        'primary/titleLarge': theme.primaryTextTheme.titleLarge,
        'primary/bodyMedium': theme.primaryTextTheme.bodyMedium,
      };

      for (final entry in styles.entries) {
        expect(
          entry.value?.fontFamily,
          AppTypography.fontFamily,
          reason: '${entry.key} is not on ${AppTypography.fontFamily}',
        );
        expect(
          entry.value?.fontFamilyFallback,
          AppTypography.fontFamilyFallback,
          reason: '${entry.key} has no Devanagari fallback',
        );
      }
    });
  }

  testWidgets('AppButton label keeps the font stack', (tester) async {
    for (final button in [
      const AppButton(label: 'Filled', onPressed: null),
      const AppButton.outlined(label: 'Outlined', onPressed: null),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(body: button),
        ),
      );

      final style = tester
          .widget<Text>(find.text(button.label))
          .style;
      final effective = DefaultTextStyle.of(
        tester.element(find.text(button.label)),
      ).style.merge(style);

      expect(effective.fontFamily, AppTypography.fontFamily);
      expect(effective.fontFamilyFallback, AppTypography.fontFamilyFallback);
    }
  });
}
