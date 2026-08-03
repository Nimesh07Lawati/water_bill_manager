// lib/app/comitee/presentation/admin_add_water_receipt_page.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_model.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_repo.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/water_billing_notifier.dart';

class AdminAddWaterReceiptPage extends ConsumerStatefulWidget {
  const AdminAddWaterReceiptPage({super.key});

  @override
  ConsumerState<AdminAddWaterReceiptPage> createState() =>
      _AdminAddWaterReceiptPageState();
}

class _AdminAddWaterReceiptPageState
    extends ConsumerState<AdminAddWaterReceiptPage> {
  final _billSearchCtrl = TextEditingController();
  DateTime _receiptDate = DateTime.now();
  PaymentMethod _method = PaymentMethod.cash;

  WaterBillingModel? _selectedBill;
  String? _billError;
  bool _isLoading = false;

  @override
  void dispose() {
    _billSearchCtrl.dispose();
    super.dispose();
  }

  bool _validate() {
    setState(() {
      _billError = _selectedBill == null ? 'Select a bill' : null;
    });
    return _billError == null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _receiptDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _receiptDate = picked);
  }

  void _selectBill(WaterBillingModel bill) {
    setState(() {
      _selectedBill = bill;
      _billSearchCtrl.text = '${bill.consumerName} · ${bill.billNumber}';
      _billError = null;
    });
  }

  Future<void> _submit() async {
    if (!_validate()) return;

    setState(() => _isLoading = true);

    final request = AddWaterReceiptRequest(
      waterBillingId: _selectedBill!.id,
      receiptDate: _receiptDate,
      paymentMethod: _method,
    );

    final repo = ref.read(addWaterReceiptRepositoryProvider);
    final result = await repo.addWaterReceipt(request);

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold(
      (failure) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => context.pop(true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final billsAsync = ref.watch(waterBillingNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Water Receipt'),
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
                      Icons.receipt_long_rounded,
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
                          'Add Water Receipt',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Record payment received for an existing bill',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            _SectionLabel(label: 'Water Bill', theme: theme),
            const SizedBox(height: 12),
            AppInput(
              label: 'Search bill / consumer',
              hintText: 'e.g. Suman Rai or WB-20260801004120',
              controller: _billSearchCtrl,
              errorText: _billError,
              onChanged: (_) {
                if (_selectedBill != null) setState(() => _selectedBill = null);
                setState(() {}); // re-run the client-side filter below
              },
            ),
            billsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(minHeight: 2),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Could not load bills',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              data: (page) {
                final query = _billSearchCtrl.text.trim().toLowerCase();
                if (_selectedBill != null || query.isEmpty) {
                  return const SizedBox.shrink();
                }
                final matches = page.items.where((b) {
                  return b.consumerName.toLowerCase().contains(query) ||
                      b.billNumber.toLowerCase().contains(query);
                }).toList();
                if (matches.isEmpty) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Column(
                    children: matches.map((bill) {
                      return ListTile(
                        dense: true,
                        title: Text(bill.consumerName),
                        subtitle: Text(
                          '${bill.billNumber} · Due Rs. ${bill.dueAmount.toStringAsFixed(0)}',
                        ),
                        onTap: () => _selectBill(bill),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
            if (_selectedBill != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Chip(
                  avatar: const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: Colors.green,
                  ),
                  label: Text(
                    'Rs. ${_selectedBill!.dueAmount.toStringAsFixed(0)} due · ${_selectedBill!.billNumber}',
                  ),
                  onDeleted: () => setState(() {
                    _selectedBill = null;
                    _billSearchCtrl.clear();
                  }),
                ),
              ),
            const SizedBox(height: 24),
            _SectionLabel(label: 'Receipt Date', theme: theme),
            const SizedBox(height: 12),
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
                      '${_receiptDate.day}/${_receiptDate.month}/${_receiptDate.year}',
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
            const SizedBox(height: 36),
            AppButton(
              label: 'Save Receipt',
              isLoading: _isLoading,
              onPressed: _submit,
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
      case PaymentMethod.creditCard:
        return 'Credit Card';
      case PaymentMethod.debitCard:
        return 'Debit Card';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.mobilePayment:
        return 'Mobile Payment';
      case PaymentMethod.cheque:
        return 'Cheque';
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
