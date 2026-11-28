// lib/app/employee/features/household/widgets/household_qr_panel.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/employee/core/services/share_services.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart';

/// Renders the household's QR code plus the labelling a meter reader needs
/// to match a printed sticker to the right meter.
///
/// The code shown is the server-issued image at [HouseholdItem.qrCode], not
/// one generated on the device: the backend is what issues these, and
/// drawing a second code here would put two divergent generations of
/// sticker on the meters.
///
/// The card is wrapped in a RepaintBoundary so [ShareService.shareQrImage]
/// can capture it — the shared PNG therefore carries the consumer name and
/// meter number alongside the code, not a bare unlabelled square.
class HouseholdQrPanel extends ConsumerStatefulWidget {
  const HouseholdQrPanel({super.key, required this.consumer});

  final HouseholdItem consumer;

  @override
  ConsumerState<HouseholdQrPanel> createState() => _HouseholdQrPanelState();
}

class _HouseholdQrPanelState extends ConsumerState<HouseholdQrPanel> {
  /// Anchors the RepaintBoundary that ShareService captures to a PNG. Owned
  /// here rather than by the caller: every screen that shows this panel
  /// wants the same share behaviour, and three of them were about to
  /// reimplement it.
  final GlobalKey _qrCardKey = GlobalKey();

  bool _isSharing = false;

  /// Rendered edge of the QR itself, and of the loading/error box that
  /// stands in for it — so the card does not resize as it loads.
  static const double _qrSize = 180;

  Future<void> _share() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    final c = widget.consumer;
    try {
      await ShareService.shareQrImage(
        qrCardKey: _qrCardKey,
        caption:
            '${c.consumerName} — Meter ${c.meterNumber}\n'
            'Scan this code in the Khaneypani app to record a meter reading.',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not share the QR code.')),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final consumer = widget.consumer;

    if (consumer.qrCode.trim().isEmpty) {
      return const _QrNotice(
        'No QR code — the server has not issued one for this household yet.',
      );
    }

    final qrAsync = ref.watch(householdQrImageProvider(consumer.qrCode));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Household QR',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),

        Center(
          child: RepaintBoundary(
            key: _qrCardKey,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                // Solid white regardless of theme: the capture is printed,
                // and a dark-mode card would render an unscannable sticker.
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: _qrSize,
                    height: _qrSize,
                    child: qrAsync.when(
                      data: (bytes) => Image.memory(
                        bytes,
                        width: _qrSize,
                        height: _qrSize,
                        fit: BoxFit.contain,
                        gaplessPlayback: true,
                        // Bytes that are not a decodable image would
                        // otherwise throw during paint.
                        errorBuilder: (_, _, _) =>
                            const _QrPlaceholder.failed(),
                      ),
                      loading: () => const _QrPlaceholder.loading(),
                      error: (_, _) => const _QrPlaceholder.failed(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    consumer.consumerName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Meter ${consumer.meterNumber}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),

        if (qrAsync.hasError) ...[
          const SizedBox(height: 8),
          Text(
            'Could not load the QR code. ${_failureMessage(qrAsync.error)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: qrAsync.hasError
              ? OutlinedButton.icon(
                  onPressed: () =>
                      ref.invalidate(householdQrImageProvider(consumer.qrCode)),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Retry'),
                )
              : OutlinedButton.icon(
                  // Sharing captures the card as it is painted, so it stays
                  // disabled until the image is actually on screen —
                  // otherwise the PNG would carry a spinner.
                  onPressed: (_isSharing || !qrAsync.hasValue) ? null : _share,
                  icon: _isSharing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_rounded, size: 18),
                  label: Text(_isSharing ? 'Preparing…' : 'Share QR'),
                ),
        ),
      ],
    );
  }

  /// Unwraps the typed [Failure] thrown by the provider; falls back to the
  /// raw string for anything else.
  static String _failureMessage(Object? error) {
    if (error is Failure) return error.message;
    return error?.toString() ?? '';
  }
}

/// Stand-in painted inside the white QR card while the image loads or when
/// it cannot be fetched. Colours are fixed rather than themed because the
/// card behind it is always white.
class _QrPlaceholder extends StatelessWidget {
  const _QrPlaceholder.loading() : _isLoading = true;
  const _QrPlaceholder.failed() : _isLoading = false;

  final bool _isLoading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: _isLoading
          ? const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.qr_code_2_rounded, size: 40, color: Colors.black26),
                SizedBox(height: 6),
                Text(
                  'QR unavailable',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
    );
  }
}

/// Framed message used where the QR panel would go when there is no code to
/// show at all.
class _QrNotice extends StatelessWidget {
  const _QrNotice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
