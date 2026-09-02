import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:water_bill_manager/app/app_core/widgets/app_inputs.dart';
import 'package:water_bill_manager/app/employee/core/widgets/create_bill_args.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_text_style.dart';

class CreateBillPage extends StatefulWidget {
  final CreateBillArgs? args;

  const CreateBillPage({super.key, this.args});

  @override
  State<CreateBillPage> createState() => _CreateBillPageState();
}

class _CreateBillPageState extends State<CreateBillPage> {
  final _customerNameController = TextEditingController();
  final _meterNumberController = TextEditingController();
  final _previousReadingController = TextEditingController();
  final _currentReadingController = TextEditingController();
  final _billMonthController = TextEditingController();

  DateTime? _selectedMonth;

  String? _customerNameError;
  String? _meterNumberError;
  String? _billMonthError;
  String? _previousReadingError;
  String? _currentReadingError;

  @override
  void initState() {
    super.initState();
    final a = widget.args;
    if (a != null) {
      if (a.customerName != null) {
        _customerNameController.text = a.customerName!;
      }
      if (a.meterNumber != null) _meterNumberController.text = a.meterNumber!;
      if (a.billMonth != null) _billMonthController.text = a.billMonth!;
      if (a.previousReading != null) {
        _previousReadingController.text = a.previousReading!.toString();
      }
    }
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _meterNumberController.dispose();
    _previousReadingController.dispose();
    _currentReadingController.dispose();
    _billMonthController.dispose();
    super.dispose();
  }

  double get _unitsUsed {
    final prev = double.tryParse(_previousReadingController.text) ?? 0;
    final curr = double.tryParse(_currentReadingController.text) ?? 0;
    return (curr - prev).clamp(0, double.infinity);
  }

  double get _totalAmount => _unitsUsed * 0.088;

  Future<void> _pickMonth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedMonth ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1),
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Select bill month',
    );
    if (picked != null) {
      setState(() {
        _selectedMonth = picked;
        _billMonthController.text =
            '${_monthName(picked.month)} ${picked.year}';
        _billMonthError = null;
      });
    }
  }

  String _monthName(int month) => [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ][month - 1];

  bool _validate() {
    String? customerNameErr;
    String? meterNumberErr;
    String? billMonthErr;
    String? previousReadingErr;
    String? currentReadingErr;

    if (_customerNameController.text.trim().isEmpty) {
      customerNameErr = 'Required';
    }
    if (_meterNumberController.text.trim().isEmpty) meterNumberErr = 'Required';
    if (_billMonthController.text.trim().isEmpty) billMonthErr = 'Required';
    if (_previousReadingController.text.trim().isEmpty) {
      previousReadingErr = 'Required';
    }
    if (_currentReadingController.text.trim().isEmpty) {
      currentReadingErr = 'Required';
    } else {
      final curr = double.tryParse(_currentReadingController.text) ?? 0;
      final prev = double.tryParse(_previousReadingController.text) ?? 0;
      if (curr < prev) currentReadingErr = 'Must be ≥ previous';
    }

    setState(() {
      _customerNameError = customerNameErr;
      _meterNumberError = meterNumberErr;
      _billMonthError = billMonthErr;
      _previousReadingError = previousReadingErr;
      _currentReadingError = currentReadingErr;
    });

    return customerNameErr == null &&
        meterNumberErr == null &&
        billMonthErr == null &&
        previousReadingErr == null &&
        currentReadingErr == null;
  }

  void _submit() {
    if (!_validate()) return;
    // TODO: pass bill data to your repository
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bill generated successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPrefilled = widget.args != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Bill'),
        centerTitle: false,
        actions: [
          if (isPrefilled)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                avatar: Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 14,
                  color: theme.colorScheme.primary,
                ),
                label: Text(
                  'QR Prefilled',
                  style: TextStyle(
                    fontSize: 11,
                    color: theme.colorScheme.primary,
                  ),
                ),
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.1,
                ),
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                visualDensity: VisualDensity.compact,
              ),
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 +
              MediaQuery.of(context).viewInsets.bottom +
              MediaQuery.of(context).padding.bottom,
        ),
        children: [
          _SectionLabel(label: 'Customer Info', theme: theme),
          const SizedBox(height: 12),

          AppInput(
            label: 'Customer Name',
            hintText: 'e.g. Shyam Sundar',
            controller: _customerNameController,
            textInputAction: TextInputAction.next,
            errorText: _customerNameError,
            onChanged: (_) {
              if (_customerNameError != null) {
                setState(() => _customerNameError = null);
              }
            },
          ),

          const SizedBox(height: 14),

          AppInput(
            label: 'Meter Number',
            hintText: 'e.g. 00123',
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
          _SectionLabel(label: 'Reading Details', theme: theme),
          const SizedBox(height: 12),

          AppInput(
            label: 'Bill Month',
            hintText: 'Tap to select',
            controller: _billMonthController,
            readOnly: true,
            onTap: _pickMonth,
            errorText: _billMonthError,
          ),

          const SizedBox(height: 14),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppInput(
                  label: 'Previous Reading',
                  hintText: '0',
                  controller: _previousReadingController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  errorText: _previousReadingError,
                  onChanged: (_) {
                    setState(() => _previousReadingError = null);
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
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.done,
                  errorText: _currentReadingError,
                  onChanged: (_) {
                    setState(() {
                      _currentReadingError = null;
                    });
                  },
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Live summary card
          AnimatedBuilder(
            animation: Listenable.merge([
              _previousReadingController,
              _currentReadingController,
            ]),
            builder: (context, _) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: 'Units Used',
                        value: '${_unitsUsed.toStringAsFixed(0)} L',
                        theme: theme,
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      _SummaryRow(
                        label: 'Rate',
                        value: 'Rs 0.088 / L',
                        theme: theme,
                      ),
                      const SizedBox(height: 10),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      _SummaryRow(
                        label: 'Total Amount',
                        value: 'Rs ${_totalAmount.toStringAsFixed(2)}',
                        theme: theme,
                        highlight: true,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.receipt_long_outlined),
              label: const Text('Create Bill'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: AppTypography.apply(
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),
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

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final ThemeData theme;
  final bool highlight;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.theme,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
          ),
        ),
        Text(
          value,
          style: highlight
              ? theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.primary,
                )
              : theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
        ),
      ],
    );
  }
}
