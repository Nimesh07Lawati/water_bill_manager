// The preview is the only way to see a slip without a printer, so it has to
// show the real bitmap at the real width — a preview that silently rendered
// nothing, or rescaled the raster, would be worse than none at all.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/services/receipt_raster.dart';
import 'package:water_bill_manager/app/app_core/widgets/receipt_preview.dart';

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

const _rows = [
  ReceiptGap(8),
  ReceiptText('Jalakanya Khaneypani', size: 30, bold: true),
  ReceiptDivider(),
  ReceiptPair('Consumer', 'राजु राई'),
  ReceiptPair('Amount Due', 'Rs. 300', size: 26, bold: true),
];

/// Opens the sheet and waits for the bitmap.
///
/// `pumpAndSettle` cannot do this: rendering the raster goes through
/// `Picture.toImage`, which is real async work that fake time never advances,
/// so the loading spinner animates forever and the pump times out.
Future<void> _openAndRender(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));

  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  await tester.pump();
}

void main() {
  setUpAll(() async {
    await _loadFont('Inter', [400, 500, 600, 700, 800]);
    await _loadFont('NotoSansDevanagari', [400, 500, 600, 700, 800]);
  });

  testWidgets('the preview shows the raster at the printer width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showReceiptPreview(context, _rows),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await _openAndRender(tester);

    expect(find.text('Print preview'), findsOneWidget);
    expect(
      find.text('58 mm paper · ${ReceiptRaster.widthDots} dots wide'),
      findsOneWidget,
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      image.width,
      ReceiptRaster.widthDots.toDouble(),
      reason: 'shown at the real dot width, not stretched to fit',
    );
    expect(
      image.filterQuality,
      FilterQuality.none,
      reason: 'smoothing would hide the roughness worth spotting',
    );
  });

  testWidgets('a custom title is used', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () =>
                    showReceiptPreview(context, _rows, title: 'Bill preview'),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await _openAndRender(tester);

    expect(find.text('Bill preview'), findsOneWidget);
  });
}
