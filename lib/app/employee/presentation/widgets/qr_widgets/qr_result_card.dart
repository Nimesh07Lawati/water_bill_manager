import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:water_bill_manager/app/employee/core/constants/app_colors.dart';

class QrResultCard extends StatelessWidget {
  final GlobalKey cardKey;
  final GlobalKey scrollKey;
  final String qrData;
  final String name;
  final String address;
  final String meterNumber;
  final String previousReading;
  final String currentReading;
  final String paidAmount;

  const QrResultCard({
    super.key,
    required this.cardKey,
    required this.scrollKey,
    required this.qrData,
    required this.name,
    required this.address,
    required this.meterNumber,
    required this.previousReading,
    required this.currentReading,
    required this.paidAmount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final units =
        ((double.tryParse(currentReading) ?? 0) -
                (double.tryParse(previousReading) ?? 0))
            .clamp(0, double.infinity);

    return RepaintBoundary(
      key: cardKey,
      child: Card(
        key: scrollKey,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: AppColors.success,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'QR Generated Successfully',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // QR Code
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outline.withOpacity(0.15),
                  ),
                ),
                child: QrImageView(
                  data: qrData,
                  version: QrVersions.auto,
                  size: 200,
                  eyeStyle: QrEyeStyle(
                    eyeShape: QrEyeShape.square,
                    color: theme.colorScheme.primary,
                  ),
                  dataModuleStyle: QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(height: 1),
              const SizedBox(height: 16),

              // Bill summary
              _DetailRow(label: 'Name', value: name),
              _DetailRow(label: 'Address', value: address),
              _DetailRow(label: 'Meter No.', value: meterNumber),
              _DetailRow(label: 'Prev Reading', value: '$previousReading L'),
              _DetailRow(label: 'Curr Reading', value: '$currentReading L'),
              _DetailRow(
                label: 'Units Used',
                value: '${units.toStringAsFixed(0)} L',
              ),
              _DetailRow(
                label: 'Paid Amount',
                value: 'Rs $paidAmount',
                highlight: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _DetailRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withOpacity(0.55),
            ),
          ),
          Text(
            value,
            style: highlight
                ? theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.primary,
                  )
                : theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
          ),
        ],
      ),
    );
  }
}
