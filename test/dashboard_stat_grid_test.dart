// The stat grid used to size its rows with a constant. That constant left
// exactly 88pt for content and English needed exactly 88pt, so switching the
// language pill to Nepali overflowed every tile by 2–4pt: Devanagari line
// boxes are taller than Latin at the same font size. The extent is measured
// from the real strings now, so these pump the grid with the fonts actually
// loaded and assert nothing overflows.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_strings.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_text_style.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_theme.dart';
import 'package:water_bill_manager/app/app_core/widgets/dashboard_widgets.dart';

Future<void> _loadFont(String family, List<int> weights) async {
  final loader = FontLoader(family);
  for (final weight in weights) {
    loader.addFont(
      File(
        'assets/fonts/$family-$weight.ttf',
      ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
    );
  }
  await loader.load();
}

// Both dashboards translate their labels now, so the samples come straight
// from AppStrings rather than being retyped here — a hand-written list drifts
// from the screen (this one still said 'Total Payment' long after the tile
// said 'Payment') and stops testing anything real.
List<String> _adminLabels(AppStrings s) => [
  s.households,
  s.thisMonth,
  s.payment,
  s.income,
  s.expense,
  s.oldDues,
];

List<String> _employeeLabels(AppStrings s) => [
  s.households,
  s.readings,
  s.bills,
  s.collection,
  s.overdue,
  s.pending,
];

List<DashboardStat> _stats(List<String> labels, AppStrings s) => [
  for (var i = 0; i < labels.length; i++)
    DashboardStat(
      label: labels[i],
      // Counts in the first two slots, money in the rest — the widest the
      // value line ever gets.
      value: i < 2 ? s.formatNumber(124) : s.formatAmount(124500),
      icon: Icons.check_rounded,
      color: const Color(0xFF5B4BE0),
    ),
];

void main() {
  setUpAll(() async {
    await _loadFont(AppTypography.fontFamily, [400, 500, 600, 700, 800]);
    await _loadFont(AppTypography.fontFamilyFallback.single, [
      400,
      500,
      600,
      700,
      800,
    ]);
  });

  Future<void> pumpGrid(
    WidgetTester tester,
    List<DashboardStat> stats, {
    double textScale = 1.0,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.lightTheme,
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: DashboardStatGrid(stats: stats),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('English admin tiles do not overflow', (tester) async {
    final s = AppStrings.en();
    await pumpGrid(tester, _stats(_adminLabels(s), s));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Nepali admin tiles do not overflow', (tester) async {
    final s = AppStrings.ne();
    await pumpGrid(tester, _stats(_adminLabels(s), s));
    expect(tester.takeException(), isNull);
  });

  testWidgets('English employee tiles do not overflow', (tester) async {
    final s = AppStrings.en();
    await pumpGrid(tester, _stats(_employeeLabels(s), s));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Nepali employee tiles do not overflow', (tester) async {
    final s = AppStrings.ne();
    await pumpGrid(tester, _stats(_employeeLabels(s), s));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Nepali tiles survive a large text scale', (tester) async {
    final s = AppStrings.ne();
    await pumpGrid(tester, _stats(_adminLabels(s), s), textScale: 1.6);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the row grows for Devanagari rather than clipping it', (
    tester,
  ) async {
    double extentOf(WidgetTester tester) {
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      return delegate.mainAxisExtent!;
    }

    final en = AppStrings.en();
    await pumpGrid(tester, _stats(_adminLabels(en), en));
    final english = extentOf(tester);

    final ne = AppStrings.ne();
    await pumpGrid(tester, _stats(_adminLabels(ne), ne));
    final nepali = extentOf(tester);

    expect(nepali, greaterThan(english));
  });

  testWidgets('stat values are legible against either surface', (tester) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      for (final accent in [
        const Color(0xFF5B4BE0), // households
        const Color(0xFF1E9C86), // new this month
        const Color(0xFF2563EB), // total payment
        const Color(0xFF16A34A), // total income
        const Color(0xFFE11D48), // total expenses
        const Color(0xFFDD7B14), // old dues
      ]) {
        final surface = theme.colorScheme.surface;
        final resolved = readableOn(surface, accent);

        final a = resolved.computeLuminance();
        final b = surface.computeLuminance();
        final ratio = (a > b
            ? (a + 0.05) / (b + 0.05)
            : (b + 0.05) / (a + 0.05));

        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '$accent on $surface is only ${ratio.toStringAsFixed(2)}:1',
        );
      }
    }
  });
}
