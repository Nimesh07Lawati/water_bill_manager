// lib/app/comitee/features/consumer/consumer_detail_sheet.dart

import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/app_core/widgets/state_views.dart';
import 'package:water_bill_manager/app/employee/core/services/share_services.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/widgets/household_qr_panel.dart';

/// Everything known about one consumer, plus the household QR to print.
class ConsumerDetailSheet extends StatefulWidget {
  const ConsumerDetailSheet({super.key, required this.consumer});

  final HouseholdItem consumer;

  @override
  State<ConsumerDetailSheet> createState() => ConsumerDetailSheetState();
}

class ConsumerDetailSheetState extends State<ConsumerDetailSheet> {
  /// Anchors the RepaintBoundary that ShareService captures to a PNG.
  final GlobalKey _qrCardKey = GlobalKey();

  bool _isSharing = false;

  Future<void> _shareQr() async {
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
    final c = widget.consumer;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      // viewInsets alone is the keyboard; the system navigation bar lives in
      // padding.bottom, and without it the Share button sat underneath the
      // device's own bar. padding.bottom is already viewPadding minus
      // viewInsets, so the two never double up.
      padding: EdgeInsets.only(
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          const SizedBox(height: 12),

          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outline.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          const SizedBox(height: 16),

          // Consumer header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      c.consumerName.isNotEmpty
                          ? c.consumerName.substring(0, 1).toUpperCase()
                          : '?',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.consumerName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        c.consumerId,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),

          // Details
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppDetailRow(
                    icon: Icons.location_on_rounded,
                    label: 'Ward',
                    value: 'Ward ${c.wardNumber}, ${c.tole}',
                  ),

                  AppDetailRow(
                    icon: Icons.speed_rounded,
                    label: 'Meter Number',
                    value: c.meterNumber,
                  ),

                  AppDetailRow(
                    icon: Icons.phone_outlined,
                    label: 'Contact',
                    value: c.contactNumber,
                  ),

                  AppDetailRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: c.email.isEmpty ? '—' : c.email,
                  ),

                  AppDetailRow(
                    icon: Icons.people_outline_rounded,
                    label: 'Family Members',
                    value: '${c.familyMember}',
                  ),

                  AppDetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Registered',
                    value: c.registrationDate,
                  ),

                  const SizedBox(height: 8),

                  // ── Household QR ────────────────────────────────────
                  // The server generates and hosts one QR per household
                  // and hands back its path as `qrCode`; this just
                  // downloads and displays that image, so the sticker on
                  // the meter always matches what the backend issued.
                  HouseholdQrPanel(
                    consumer: c,
                    cardKey: _qrCardKey,
                    isSharing: _isSharing,
                    onShare: _shareQr,
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
