import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';

/// NOTE: field set assumed — swap for your real payment model/enum.
enum PaymentMethod { cash, esewa, khalti, bankTransfer }

class AdminAddWaterPaymentPage extends ConsumerStatefulWidget {
  const AdminAddWaterPaymentPage({super.key});

  @override
  ConsumerState<AdminAddWaterPaymentPage> createState() =>
      _AdminAddWaterPaymentPageState();
}

class _AdminAddWaterPaymentPageState
    extends ConsumerState<AdminAddWaterPaymentPage> {
  final _consumerCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _referenceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _paymentDate = DateTime.now();
  PaymentMethod _method = PaymentMethod.cash;

  String? _consumerError;
  String? _amountError;

  bool _isLoading = false;

  @override
  void dispose() {
    _consumerCtrl.dispose();
    _amountCtrl.dispose();
    _referenceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  bool _validate(AppStrings s) {
    setState(() {
      _consumerError = _consumerCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : null;
      _amountError = _amountCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : double.tryParse(_amountCtrl.text.trim()) == null
          ? s.enterValidNumber
          : null;
    });
    return [_consumerError, _amountError].every((e) => e == null);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _paymentDate = picked);
  }

  Future<void> _submit(AppStrings s) async {
    if (!_validate(s)) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));

    // TODO: build & save your payment model here (replace map with real model)
    final newPayment = {
      'consumer': _consumerCtrl.text.trim(),
      'amount': double.tryParse(_amountCtrl.text.trim()) ?? 0,
      'method': _method.name,
      'reference': _referenceCtrl.text.trim(),
      'notes': _notesCtrl.text.trim(),
      'paymentDate': _paymentDate,
    };

    if (mounted) {
      setState(() => _isLoading = false);
      context.pop(newPayment);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Water Payment'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.secondary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                      ),
                    ),
                    child: const Icon(
                      Icons.payments_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Water Payment',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Record a payment received from a consumer',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            _SectionLabel(label: 'Consumer', theme: theme),
            const SizedBox(height: 12),
            AppInput(
              label: 'Consumer / Meter No.',
              hintText: 'e.g. WB-001',
              controller: _consumerCtrl,
              errorText: _consumerError,
              onChanged: (_) {
                if (_consumerError != null)
                  setState(() => _consumerError = null);
              },
            ),
            const SizedBox(height: 24),
            _SectionLabel(label: 'Payment Details', theme: theme),
            const SizedBox(height: 12),
            AppInput(
              label: 'Amount Paid',
              hintText: 'e.g. 500',
              controller: _amountCtrl,
              errorText: _amountError,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                if (_amountError != null) setState(() => _amountError = null);
              },
            ),
            const SizedBox(height: 14),
            AppInput(
              label: 'Reference / Transaction No. (optional)',
              hintText: 'e.g. TXN-93821',
              controller: _referenceCtrl,
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_paymentDate.day}/${_paymentDate.month}/${_paymentDate.year}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _SectionLabel(label: 'Payment Method', theme: theme),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: PaymentMethod.values.map((m) {
                final isSelected = _method == m;
                return ChoiceChip(
                  label: Text(_methodLabel(m)),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _method = m),
                  selectedColor: theme.colorScheme.primary.withValues(
                    alpha: 0.15,
                  ),
                  labelStyle: TextStyle(
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            _SectionLabel(label: 'Notes', theme: theme),
            const SizedBox(height: 12),
            AppInput(
              label: 'Notes (optional)',
              hintText: 'Any additional remarks',
              controller: _notesCtrl,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 36),
            AppButton(
              label: 'Save Payment',
              isLoading: _isLoading,
              onPressed: () => _submit(s),
            ),
          ],
        ),
      ),
    );
  }

  String _methodLabel(PaymentMethod m) {
    switch (m) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.esewa:
        return 'eSewa';
      case PaymentMethod.khalti:
        return 'Khalti';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.theme});
  final String label;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
