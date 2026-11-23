// lib/app/app_core/widgets/receipt_preview.dart

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:water_bill_manager/app/app_core/services/receipt_raster.dart';

/// Shows the slip exactly as the printer will receive it.
///
/// Not a mock-up: this is the same [ReceiptRaster] bitmap that gets packed
/// into the ESC/POS commands, shown at the real 384-dot width. What appears
/// here is what comes out of the printer, which is the only way to check a
/// receipt's layout and its Devanagari without a printer to hand.
Future<void> showReceiptPreview(
  BuildContext context,
  List<ReceiptRow> rows, {
  String title = 'Print preview',
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _ReceiptPreviewSheet(rows: rows, title: title),
  );
}

class _ReceiptPreviewSheet extends StatefulWidget {
  const _ReceiptPreviewSheet({required this.rows, required this.title});

  final List<ReceiptRow> rows;
  final String title;

  @override
  State<_ReceiptPreviewSheet> createState() => _ReceiptPreviewSheetState();
}

class _ReceiptPreviewSheetState extends State<_ReceiptPreviewSheet> {
  late final Future<Uint8List> _png = _render();

  Future<Uint8List> _render() async {
    final image = await ReceiptRaster.render(widget.rows);
    // Encoded rather than handed over as raw pixels so Image.memory can take
    // it directly; the bitmap itself is untouched.
    return Uint8List.fromList(img.encodePng(image));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outline.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '58 mm paper · ${ReceiptRaster.widthDots} dots wide',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),

          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.55,
            ),
            child: FutureBuilder<Uint8List>(
              future: _png,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return _Message(
                    icon: Icons.error_outline_rounded,
                    text: 'Could not render the receipt.',
                    theme: theme,
                  );
                }
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                return SingleChildScrollView(
                  child: Center(
                    // Always on white, in both themes — thermal paper is
                    // white, and previewing dark-on-dark would be a lie.
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Image.memory(
                        snapshot.data!,
                        width: ReceiptRaster.widthDots.toDouble(),
                        // The bitmap is 1-bit in spirit; smoothing it would
                        // hide exactly the roughness worth spotting here.
                        filterQuality: FilterQuality.none,
                        isAntiAlias: false,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    required this.theme,
  });

  final IconData icon;
  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(icon, size: 34, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
