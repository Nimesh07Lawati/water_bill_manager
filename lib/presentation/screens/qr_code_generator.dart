import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:water_bill_manager/core/constants/app_colors.dart';
import 'package:water_bill_manager/presentation/widgets/app_inputs.dart';

class QrGeneratorPage extends StatefulWidget {
  const QrGeneratorPage({super.key});

  @override
  State<QrGeneratorPage> createState() => _QrGeneratorPageState();
}

class _QrGeneratorPageState extends State<QrGeneratorPage> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _meterNumberController = TextEditingController();
  final _previousReadingController = TextEditingController();
  final _currentReadingController = TextEditingController();
  final _paidAmountController = TextEditingController();

  String? _nameError;
  String? _addressError;
  String? _meterNumberError;
  String? _previousReadingError;
  String? _currentReadingError;
  String? _paidAmountError;

  String? _qrData;
  bool _isSharing = false;

  // Key to capture QR card as image for sharing
  final _qrCardKey = GlobalKey();
  final _scrollKey = GlobalKey();

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _meterNumberController.dispose();
    _previousReadingController.dispose();
    _currentReadingController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }

  bool _validate() {
    String? nameErr;
    String? addressErr;
    String? meterErr;
    String? prevErr;
    String? currErr;
    String? paidErr;

    if (_nameController.text.trim().isEmpty) nameErr = 'Required';
    if (_addressController.text.trim().isEmpty) addressErr = 'Required';
    if (_meterNumberController.text.trim().isEmpty) meterErr = 'Required';
    if (_previousReadingController.text.trim().isEmpty) prevErr = 'Required';
    if (_currentReadingController.text.trim().isEmpty) {
      currErr = 'Required';
    } else {
      final curr = double.tryParse(_currentReadingController.text) ?? 0;
      final prev = double.tryParse(_previousReadingController.text) ?? 0;
      if (curr < prev) currErr = 'Must be ≥ previous';
    }
    if (_paidAmountController.text.trim().isEmpty) {
      paidErr = 'Required';
    } else if (double.tryParse(_paidAmountController.text) == null) {
      paidErr = 'Invalid amount';
    }

    setState(() {
      _nameError = nameErr;
      _addressError = addressErr;
      _meterNumberError = meterErr;
      _previousReadingError = prevErr;
      _currentReadingError = currErr;
      _paidAmountError = paidErr;
    });

    return nameErr == null &&
        addressErr == null &&
        meterErr == null &&
        prevErr == null &&
        currErr == null &&
        paidErr == null;
  }

  void _generate() {
    if (!_validate()) return;

    final prev = double.tryParse(_previousReadingController.text) ?? 0;
    final curr = double.tryParse(_currentReadingController.text) ?? 0;
    final units = (curr - prev).clamp(0, double.infinity);
    final paid = double.tryParse(_paidAmountController.text) ?? 0;

    final data = [
      'NAME:${_nameController.text.trim()}',
      'ADDRESS:${_addressController.text.trim()}',
      'METER:${_meterNumberController.text.trim()}',
      'PREV:${prev.toStringAsFixed(0)}',
      'CURR:${curr.toStringAsFixed(0)}',
      'UNITS:${units.toStringAsFixed(0)}',
      'PAID:${paid.toStringAsFixed(2)}',
    ].join('|');

    setState(() => _qrData = data);

    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scrollKey.currentContext != null) {
        Scrollable.ensureVisible(
          _scrollKey.currentContext!,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _reset() {
    setState(() {
      _qrData = null;
      _nameController.clear();
      _addressController.clear();
      _meterNumberController.clear();
      _previousReadingController.clear();
      _currentReadingController.clear();
      _paidAmountController.clear();
    });
  }

  // Captures the QR card widget as PNG bytes
  Future<Uint8List?> _captureQrImage() async {
    try {
      final boundary =
          _qrCardKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }

  Future<void> _shareText() async {
    final prev = double.tryParse(_previousReadingController.text) ?? 0;
    final curr = double.tryParse(_currentReadingController.text) ?? 0;
    final units = (curr - prev).clamp(0, double.infinity);

    final message =
        '''
💧 Water Bill Receipt
──────────────────────
👤 Name       : ${_nameController.text.trim()}
📍 Address    : ${_addressController.text.trim()}
🔢 Meter No.  : ${_meterNumberController.text.trim()}
📊 Prev Reading : ${prev.toStringAsFixed(0)} L
📊 Curr Reading : ${curr.toStringAsFixed(0)} L
💦 Units Used   : ${units.toStringAsFixed(0)} L
💰 Paid Amount  : Rs ${_paidAmountController.text.trim()}
──────────────────────
Generated via Water Bill Manager''';

    await SharePlus.instance.share(ShareParams(text: message));
  }

  Future<void> _shareImage() async {
    setState(() => _isSharing = true);
    try {
      final bytes = await _captureQrImage();
      if (bytes == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not capture QR image')),
          );
        }
        return;
      }

      final prev = double.tryParse(_previousReadingController.text) ?? 0;
      final curr = double.tryParse(_currentReadingController.text) ?? 0;
      final units = (curr - prev).clamp(0, double.infinity);

      final caption =
          '💧 Water Bill | ${_nameController.text.trim()} '
          '| Units: ${units.toStringAsFixed(0)} L '
          '| Paid: Rs ${_paidAmountController.text.trim()}';

      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'image/png',
              name: 'water_bill_qr.png',
            ),
          ],
          text: caption,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _showShareSheet() {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurface.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Share Bill',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Choose how you want to share this bill',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.55),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _ShareOption(
                    icon: Icons.image_outlined,
                    label: 'Share QR\nImage',
                    color: theme.colorScheme.primary,
                    onTap: () {
                      Navigator.pop(context);
                      _shareImage();
                    },
                  ),
                  const SizedBox(width: 12),
                  _ShareOption(
                    icon: Icons.message_outlined,
                    label: 'Share as\nText',
                    color: AppColors.success,
                    onTap: () {
                      Navigator.pop(context);
                      _shareText();
                    },
                  ),
                  const SizedBox(width: 12),
                  _ShareOption(
                    icon: Icons.copy_outlined,
                    label: 'Copy\nDetails',
                    color: AppColors.warning,
                    onTap: () {
                      Navigator.pop(context);
                      _copyToClipboard();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _copyToClipboard() {
    final prev = double.tryParse(_previousReadingController.text) ?? 0;
    final curr = double.tryParse(_currentReadingController.text) ?? 0;
    final units = (curr - prev).clamp(0, double.infinity);

    final text =
        'Water Bill | '
        'Name: ${_nameController.text.trim()} | '
        'Meter: ${_meterNumberController.text.trim()} | '
        'Units: ${units.toStringAsFixed(0)} L | '
        'Paid: Rs ${_paidAmountController.text.trim()}';

    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bill details copied to clipboard')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Generator'),
        centerTitle: false,
        actions: [
          if (_qrData != null)
            TextButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Reset'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Customer Info ──────────────────────────────────────
          _SectionLabel(label: 'Customer Info', theme: theme),
          const SizedBox(height: 12),

          AppInput(
            label: 'Full Name',
            hintText: 'e.g. Raman Upanya',
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            errorText: _nameError,
            onChanged: (_) {
              if (_nameError != null) setState(() => _nameError = null);
            },
          ),
          const SizedBox(height: 14),

          AppInput(
            label: 'Address',
            hintText: 'e.g. Kathmandu-10, Baneshwor',
            controller: _addressController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            errorText: _addressError,
            onChanged: (_) {
              if (_addressError != null) setState(() => _addressError = null);
            },
          ),
          const SizedBox(height: 14),

          AppInput(
            label: 'Meter Number',
            hintText: 'e.g. MTR-00123',
            controller: _meterNumberController,
            textInputAction: TextInputAction.next,
            errorText: _meterNumberError,
            onChanged: (_) {
              if (_meterNumberError != null) {
                setState(() => _meterNumberError = null);
              }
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
                  controller: _previousReadingController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  errorText: _previousReadingError,
                  onChanged: (_) {
                    if (_previousReadingError != null) {
                      setState(() => _previousReadingError = null);
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppInput(
                  label: 'Current Reading',
                  hintText: '0',
                  controller: _currentReadingController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  errorText: _currentReadingError,
                  onChanged: (_) {
                    if (_currentReadingError != null) {
                      setState(() => _currentReadingError = null);
                    }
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
            controller: _paidAmountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            errorText: _paidAmountError,
            onChanged: (_) {
              if (_paidAmountError != null) {
                setState(() => _paidAmountError = null);
              }
            },
          ),

          const SizedBox(height: 28),

          // ── Generate button ────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _generate,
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

          // ── QR Result ─────────────────────────────────────────
          if (_qrData != null) ...[
            const SizedBox(height: 32),
            _QrResultCard(
              cardKey: _qrCardKey,
              scrollKey: _scrollKey,
              qrData: _qrData!,
              name: _nameController.text.trim(),
              address: _addressController.text.trim(),
              meterNumber: _meterNumberController.text.trim(),
              previousReading: _previousReadingController.text.trim(),
              currentReading: _currentReadingController.text.trim(),
              paidAmount: _paidAmountController.text.trim(),
            ),
            const SizedBox(height: 16),

            // ── Share button ───────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isSharing ? null : _showShareSheet,
                icon: _isSharing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.share_outlined),
                label: Text(_isSharing ? 'Preparing...' : 'Share Bill'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}

// ── QR Result Card ─────────────────────────────────────────────────────────────

class _QrResultCard extends StatelessWidget {
  final GlobalKey cardKey;
  final GlobalKey scrollKey;
  final String qrData;
  final String name;
  final String address;
  final String meterNumber;
  final String previousReading;
  final String currentReading;
  final String paidAmount;

  const _QrResultCard({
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

    // RepaintBoundary wraps the card so we can capture it as an image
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

// ── Share option tile ──────────────────────────────────────────────────────────

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShareOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────────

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
