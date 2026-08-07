// lib/app/comitee/presentation/admin_add_water_receipt_page.dart

import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/water_billing_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/water_receipt_repo.dart';

class AdminAddWaterReceiptPage extends ConsumerStatefulWidget {
  const AdminAddWaterReceiptPage({super.key});

  @override
  ConsumerState<AdminAddWaterReceiptPage> createState() =>
      _AdminAddWaterReceiptPageState();
}

class _AdminAddWaterReceiptPageState
    extends ConsumerState<AdminAddWaterReceiptPage> {
  DateTime _receiptDate = DateTime.now();
  PaymentMethod _method = PaymentMethod.cash;

  WaterBillingModel? _selectedBill;
  String? _billError;
  bool _isLoading = false;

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

  Future<void> _submit() async {
    if (!_validate()) return;

    setState(() => _isLoading = true);

    final request = AddWaterReceiptRequest(
      waterBillingId: _selectedBill!.id,
      receiptDate: _receiptDate,
      paymentMethod: _method,
    );

    final repo = ref.read(waterReceiptRepositoryProvider);
    final result = await repo.addWaterReceipt(request);

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold(
      (failure) {
        SnackbarService.showTop(
          context,
          failure.message,
          icon: Icons.error_outline_rounded,
          backgroundColor: Colors.red.shade600,
        );
      },
      (_) {
        SnackbarService.showTop(
          context,
          'Receipt added successfully',
          icon: Icons.check_circle_outline_rounded,
          backgroundColor: Colors.green.shade600,
        );
        ref.read(activityNotifierProvider.notifier).refresh();
        context.pop(true);
      },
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
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionLabel(label: 'Water Bill', theme: theme),
            const SizedBox(height: 12),
            billsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(minHeight: 2),
              ),
              error: (err, _) => Text(
                'Could not load bills',
                style: theme.textTheme.bodySmall,
              ),
              data: (page) {
                return DropdownButtonFormField<WaterBillingModel>(
                  initialValue: _selectedBill,
                  isExpanded: true,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerLow,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: theme.colorScheme.outline.withValues(
                          alpha: 0.12,
                        ),
                      ),
                    ),
                    errorText: _billError,
                    hintText: 'Select a bill',
                  ),
                  items: page.items.map((bill) {
                    return DropdownMenuItem(
                      value: bill,
                      child: Text(
                        '${bill.consumerName} · ${bill.billNumber} · Rs. ${bill.dueAmount.toStringAsFixed(0)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (bill) {
                    setState(() {
                      _selectedBill = bill;
                      _billError = null;
                    });
                  },
                );
              },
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
