import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:water_bill_manager/app/employee/core/services/share_services.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/qr_widgets/qr_form_section.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/qr_widgets/qr_result_card.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/qr_widgets/share_widget.dart';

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

  // Helper methods for sharing
  String _getBillText() {
    final prev = double.tryParse(_previousReadingController.text) ?? 0;
    final curr = double.tryParse(_currentReadingController.text) ?? 0;
    final units = (curr - prev).clamp(0, double.infinity);

    return '''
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
  }

  String _getBillCaption() {
    final prev = double.tryParse(_previousReadingController.text) ?? 0;
    final curr = double.tryParse(_currentReadingController.text) ?? 0;
    final units = (curr - prev).clamp(0, double.infinity);

    return '💧 Water Bill | ${_nameController.text.trim()} '
        '| Units: ${units.toStringAsFixed(0)} L '
        '| Paid: Rs ${_paidAmountController.text.trim()}';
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
        padding: const EdgeInsets.fromLTRB(
          20,
          20,
          20,
          100,
        ), // Added bottom padding
        children: [
          // ── Form Section ──────────────────────────────────────
          QrFormSection(
            nameController: _nameController,
            addressController: _addressController,
            meterNumberController: _meterNumberController,
            previousReadingController: _previousReadingController,
            currentReadingController: _currentReadingController,
            paidAmountController: _paidAmountController,
            nameError: _nameError,
            addressError: _addressError,
            meterNumberError: _meterNumberError,
            previousReadingError: _previousReadingError,
            currentReadingError: _currentReadingError,
            paidAmountError: _paidAmountError,
            onGenerate: _generate,
          ),

          // ── QR Result ─────────────────────────────────────────
          if (_qrData != null) ...[
            const SizedBox(height: 32),
            QrResultCard(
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
                onPressed: _isSharing
                    ? null
                    : () {
                        showShareSheet(
                          context: context,
                          onShareImage: _shareImage,
                          onShareText: _shareText,
                          onCopy: _copyToClipboard,
                        );
                      },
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

  // Share methods
  Future<void> _shareText() async {
    await ShareService.shareText(_getBillText());
  }

  Future<void> _shareImage() async {
    setState(() => _isSharing = true);
    try {
      await ShareService.shareQrImage(
        qrCardKey: _qrCardKey,
        caption: _getBillCaption(),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: _getBillText()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bill details copied to clipboard')),
    );
  }
}
