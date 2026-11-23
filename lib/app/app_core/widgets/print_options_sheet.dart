// lib/app/app_core/widgets/print_options_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/providers/thermal_printer_providers.dart';
import 'package:water_bill_manager/app/app_core/services/escpos_receipt.dart';
import 'package:water_bill_manager/app/app_core/services/snackbar_services.dart';
import 'package:water_bill_manager/app/app_core/services/thermal_printer_service.dart';

/// Where a bill should be sent.
enum PrintTarget {
  /// Straight to the paired 58 mm Bluetooth receipt printer.
  thermal,

  /// The Android print dialog / share sheet, via a PDF.
  pdf,

  /// Open the picker first — either nothing is saved yet, or the user wants
  /// a different printer.
  choosePrinter,

  /// Show the slip on screen instead of printing it.
  preview,
}

Future<PrintTarget?> showPrintOptionsSheet(BuildContext context) {
  return showModalBottomSheet<PrintTarget>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _PrintOptionsSheet(),
  );
}

class _PrintOptionsSheet extends ConsumerWidget {
  const _PrintOptionsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final saved = ref.watch(savedPrinterProvider).value;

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
          const _GrabHandle(),
          const SizedBox(height: 18),
          Text(
            'Print bill',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),

          // Bluetooth Classic is Android-only for third-party apps, so this
          // row simply is not offered on iOS.
          if (ThermalPrinterService.isSupported)
            _OptionTile(
              icon: Icons.receipt_long_rounded,
              title: 'Receipt printer',
              subtitle: saved == null
                  ? 'Choose a paired Bluetooth printer'
                  : '58 mm · ${saved.name}',
              onTap: () => Navigator.of(context).pop(
                saved == null ? PrintTarget.choosePrinter : PrintTarget.thermal,
              ),
              trailing: saved == null
                  ? null
                  : TextButton(
                      onPressed: () =>
                          Navigator.of(context).pop(PrintTarget.choosePrinter),
                      child: const Text('Change'),
                    ),
            ),
          if (ThermalPrinterService.isSupported) const SizedBox(height: 10),

          _OptionTile(
            icon: Icons.picture_as_pdf_rounded,
            title: 'PDF',
            subtitle: 'Save, share, or send to a Wi-Fi printer',
            onTap: () => Navigator.of(context).pop(PrintTarget.pdf),
          ),
          const SizedBox(height: 10),

          _OptionTile(
            icon: Icons.visibility_outlined,
            title: 'Preview',
            subtitle: 'See the slip without printing it',
            onTap: () => Navigator.of(context).pop(PrintTarget.preview),
          ),
        ],
      ),
    );
  }
}

/// The paired-device list. Pairing itself stays in Android's Bluetooth
/// settings, because it needs a PIN prompt only the OS can show.
Future<ThermalPrinter?> showPrinterPickerSheet(BuildContext context) {
  return showModalBottomSheet<ThermalPrinter>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => const _PrinterPickerSheet(),
  );
}

class _PrinterPickerSheet extends ConsumerWidget {
  const _PrinterPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final printers = ref.watch(pairedPrintersProvider);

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
          const _GrabHandle(),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Select printer',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Refresh',
                onPressed: () => ref.invalidate(pairedPrintersProvider),
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Pair the printer in Android Bluetooth settings first, then pick '
            'it here.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),

          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.4,
            ),
            child: printers.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => _PickerMessage(
                icon: Icons.bluetooth_disabled_rounded,
                message: err is ThermalPrinterException
                    ? err.message
                    : 'Could not read the list of paired devices.',
              ),
              data: (items) => items.isEmpty
                  ? const _PickerMessage(
                      icon: Icons.bluetooth_searching_rounded,
                      message:
                          'No paired Bluetooth devices found. Pair the '
                          'printer in Settings, then tap refresh.',
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final printer = items[index];
                        return _OptionTile(
                          icon: Icons.print_rounded,
                          title: printer.name,
                          subtitle: printer.address,
                          // A text-only slip, so a blank bill can be told
                          // apart from a dead connection without guessing.
                          trailing: IconButton(
                            tooltip: 'Print test page',
                            icon: const Icon(Icons.description_outlined),
                            onPressed: () =>
                                _printTestPage(context, ref, printer),
                          ),
                          onTap: () async {
                            final navigator = Navigator.of(context);
                            // Switching printers has to drop the old socket:
                            // the plugin only holds one at a time.
                            await ref
                                .read(thermalPrinterServiceProvider)
                                .disconnect();
                            await ref
                                .read(savedPrinterProvider.notifier)
                                .save(printer);
                            navigator.pop(printer);
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sends the plain-text test slip, leaving the picker open so the user can
/// try another printer if nothing comes out.
Future<void> _printTestPage(
  BuildContext context,
  WidgetRef ref,
  ThermalPrinter printer,
) async {
  try {
    final units = await buildTestPrint();
    await ref.read(thermalPrinterServiceProvider).printReceipt(units, printer);

    if (!context.mounted) return;
    SnackbarService.showTop(
      context,
      'Test page sent to ${printer.name}',
      icon: Icons.check_circle_outline_rounded,
      backgroundColor: Colors.green.shade600,
    );
  } on ThermalPrinterException catch (e) {
    if (!context.mounted) return;
    SnackbarService.showTop(
      context,
      e.message,
      icon: Icons.print_disabled_rounded,
      backgroundColor: Colors.red.shade600,
    );
  } catch (_) {
    if (!context.mounted) return;
    SnackbarService.showTop(
      context,
      'Could not reach the printer',
      icon: Icons.error_outline_rounded,
      backgroundColor: Colors.red.shade600,
    );
  }
}

// ── Pieces ────────────────────────────────────────────────────────────────────

class _GrabHandle extends StatelessWidget {
  const _GrabHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: theme.colorScheme.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerMessage extends StatelessWidget {
  const _PickerMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Icon(icon, size: 34, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 10),
          Text(
            message,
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
