// lib/app/comitee/presentation/admin_add_water_receipt_page.dart

import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/add_water_receipt_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/water_payment_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/receipt/data/water_receipt_repo.dart';

class EmployeeAddWaterReceiptPage extends ConsumerStatefulWidget {
  const EmployeeAddWaterReceiptPage({super.key, this.initialPayment});

  /// Pre-selected payment when navigating here from a specific payment tile
  /// (e.g. the "Add Receipt" button on the water payments list).
  final WaterPaymentModel? initialPayment;

  @override
  ConsumerState<EmployeeAddWaterReceiptPage> createState() =>
      _EmployeeAddWaterReceiptPageState();
}

class _EmployeeAddWaterReceiptPageState
    extends ConsumerState<EmployeeAddWaterReceiptPage> {
  DateTime _receiptDate = DateTime.now();
  PaymentMethod _method = PaymentMethod.cash;

  WaterPaymentModel? _selectedPayment;
  String? _paymentError;
  bool _isLoading = false;

  // Set from widget.initialPayment; cleared once we've matched it against a
  // real item instance from the provider's list (needed because
  // DropdownButtonFormField requires its value to be `==` one of its items —
  // the instance passed in via the constructor won't match unless we swap it
  // for the one that comes back from the live list).
  String? _pendingInitialPaymentId;

  @override
  void initState() {
    super.initState();
    _selectedPayment = widget.initialPayment;
    _pendingInitialPaymentId = widget.initialPayment?.id;
  }

  bool _validate() {
    setState(() {
      _paymentError = _selectedPayment == null ? 'Select a payment' : null;
    });
    return _paymentError == null;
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
      waterPaymentId: _selectedPayment!.id,
      receiptDate: _receiptDate,
      paidAmount: _selectedPayment!.paidAmount,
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
    final paymentsAsync = ref.watch(waterPaymentNotifierProvider);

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
            _SectionLabel(label: 'Water Payment', theme: theme),
            const SizedBox(height: 12),
            paymentsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(minHeight: 2),
              ),
              error: (err, _) => Text(
                'Could not load payments',
                style: theme.textTheme.bodySmall,
              ),
              data: (page) {
                // If we arrived here pre-targeting a payment, swap it for the
                // matching instance from the live list so the dropdown's
                // value is recognized among its items. Only attempted once.
                if (_pendingInitialPaymentId != null) {
                  final match = page.items.where(
                    (p) => p.id == _pendingInitialPaymentId,
                  );
                  if (match.isNotEmpty) {
                    _selectedPayment = match.first;
                  }
                  _pendingInitialPaymentId = null;
                }

                return DropdownButtonFormField<WaterPaymentModel>(
                  initialValue: _selectedPayment,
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
                    errorText: _paymentError,
                    hintText: 'Select a payment',
                  ),
                  items: page.items.map((payment) {
                    return DropdownMenuItem(
                      value: payment,
                      child: Text(
                        '${payment.consumerName} · ${payment.paymentNumber} · Rs. ${payment.paidAmount.toStringAsFixed(0)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (payment) {
                    setState(() {
                      _selectedPayment = payment;
                      _paymentError = null;
                    });
                  },
                );
              },
            ),
            if (_selectedPayment != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.currency_rupee_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Amount: Rs. ${_selectedPayment!.paidAmount.toStringAsFixed(0)}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
