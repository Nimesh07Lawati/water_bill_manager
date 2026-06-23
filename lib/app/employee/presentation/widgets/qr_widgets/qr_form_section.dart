import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/app_inputs.dart';

class QrFormSection extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController addressController;
  final TextEditingController meterNumberController;
  final TextEditingController previousReadingController;
  final TextEditingController currentReadingController;
  final TextEditingController paidAmountController;

  final String? nameError;
  final String? addressError;
  final String? meterNumberError;
  final String? previousReadingError;
  final String? currentReadingError;
  final String? paidAmountError;

  final VoidCallback onGenerate;

  const QrFormSection({
    super.key,
    required this.nameController,
    required this.addressController,
    required this.meterNumberController,
    required this.previousReadingController,
    required this.currentReadingController,
    required this.paidAmountController,
    this.nameError,
    this.addressError,
    this.meterNumberError,
    this.previousReadingError,
    this.currentReadingError,
    this.paidAmountError,
    required this.onGenerate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Customer Info ──────────────────────────────────────
        _SectionLabel(label: 'Customer Info', theme: theme),
        const SizedBox(height: 12),

        AppInput(
          label: 'Full Name',
          hintText: 'e.g. Raman Upanya',
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          errorText: nameError,
          onChanged: (_) {
            // Error clearing handled by parent
          },
        ),
        const SizedBox(height: 14),

        AppInput(
          label: 'Address',
          hintText: 'e.g. Kathmandu-10, Baneshwor',
          controller: addressController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          errorText: addressError,
          onChanged: (_) {
            // Error clearing handled by parent
          },
        ),
        const SizedBox(height: 14),

        AppInput(
          label: 'Meter Number',
          hintText: 'e.g. MTR-00123',
          controller: meterNumberController,
          textInputAction: TextInputAction.next,
          errorText: meterNumberError,
          onChanged: (_) {
            // Error clearing handled by parent
          },
        ),

        const SizedBox(height: 24),

        // ── Meter Reading ──────────────────────────────────────
        _SectionLabel(label: 'Meter Reading', theme: theme),
        const SizedBox(height: 12),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppInput(
                label: 'Previous Reading',
                hintText: '0',
                controller: previousReadingController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                errorText: previousReadingError,
                onChanged: (_) {
                  // Error clearing handled by parent
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppInput(
                label: 'Current Reading',
                hintText: '0',
                controller: currentReadingController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                errorText: currentReadingError,
                onChanged: (_) {
                  // Error clearing handled by parent
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // ── Payment ────────────────────────────────────────────
        _SectionLabel(label: 'Payment', theme: theme),
        const SizedBox(height: 12),

        AppInput(
          label: 'Paid Amount (Rs)',
          hintText: 'e.g. 54.56',
          controller: paidAmountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          errorText: paidAmountError,
          onChanged: (_) {
            // Error clearing handled by parent
          },
        ),

        const SizedBox(height: 28),

        // ── Generate button ────────────────────────────────────
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: onGenerate,
            icon: const Icon(Icons.qr_code_2_outlined),
            label: const Text('Generate QR Code'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final ThemeData theme;
  const _SectionLabel({required this.label, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w500,
        color: theme.colorScheme.primary,
      ),
    );
  }
}
