import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CreateBillPage extends StatefulWidget {
  const CreateBillPage({super.key});

  @override
  State<CreateBillPage> createState() => _CreateBillPageState();
}

class _CreateBillPageState extends State<CreateBillPage> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _meterNumberController = TextEditingController();
  final _previousReadingController = TextEditingController();
  final _currentReadingController = TextEditingController();
  final _billMonthController = TextEditingController();

  DateTime? _selectedMonth;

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

  /// Adjust rate per your billing logic
  double get _totalAmount => _unitsUsed * 0.088;

  Future<void> _pickMonth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    // TODO: pass bill data to your repository
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bill generated successfully!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Generate Bill')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _SectionLabel(label: 'Customer Info', theme: theme),
            const SizedBox(height: 12),

            _AppTextField(
              controller: _customerNameController,
              label: 'Customer Name',
              hint: 'e.g. Abraham Lincoln',
              icon: Icons.person_outline,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),

            const SizedBox(height: 14),

            _AppTextField(
              controller: _meterNumberController,
              label: 'Meter Number',
              hint: 'e.g. MTR-00123',
              icon: Icons.speed_outlined,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),

            const SizedBox(height: 24),
            _SectionLabel(label: 'Reading Details', theme: theme),
            const SizedBox(height: 12),

            _AppTextField(
              controller: _billMonthController,
              label: 'Bill Month',
              hint: 'Tap to select',
              icon: Icons.calendar_month_outlined,
              readOnly: true,
              onTap: _pickMonth,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _AppTextField(
                    controller: _previousReadingController,
                    label: 'Previous Reading',
                    hint: '0',
                    icon: Icons.first_page,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _AppTextField(
                    controller: _currentReadingController,
                    label: 'Current Reading',
                    hint: '0',
                    icon: Icons.last_page,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Required';
                      final curr = double.tryParse(v) ?? 0;
                      final prev =
                          double.tryParse(_previousReadingController.text) ?? 0;
                      if (curr < prev) return 'Must be ≥ previous';
                      return null;
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            /// Live summary card
            Card(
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
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Generate Bill'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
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
            color: theme.textTheme.bodySmall?.color?.withOpacity(0.6),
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

class _AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;

  const _AppTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.readOnly = false,
    this.onTap,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withOpacity(0.3),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withOpacity(0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.primary),
        ),
        filled: true,
        fillColor: theme.colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }
}
