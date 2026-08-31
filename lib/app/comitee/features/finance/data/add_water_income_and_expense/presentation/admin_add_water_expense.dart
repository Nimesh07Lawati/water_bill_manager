// lib/app/comitee/features/finance/presentation/admin_add_water_expense_page.dart

import 'package:water_bill_manager/app/app_core/constants/enums/payment_methods.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_expense_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/presentation/water_expense_categpry_repo.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/add_water_income_and_expense/water_expense_category_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_expense_repo.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_notifier.dart';

class AdminAddWaterExpensePage extends ConsumerStatefulWidget {
  const AdminAddWaterExpensePage({super.key});

  @override
  ConsumerState<AdminAddWaterExpensePage> createState() =>
      _AdminAddWaterExpensePageState();
}

class _AdminAddWaterExpensePageState
    extends ConsumerState<AdminAddWaterExpensePage> {
  final _vendorCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  DateTime _expensesDate = DateTime.now();
  PaymentMethod _method = PaymentMethod.cash;
  WaterExpenseCategoryModel? _selectedCategory;

  String? _vendorError;
  String? _categoryError;
  String? _amountError;
  bool _isLoading = false;

  @override
  void dispose() {
    _vendorCtrl.dispose();
    _amountCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  bool _validate() {
    setState(() {
      _vendorError = _vendorCtrl.text.trim().isEmpty
          ? 'Vendor name is required'
          : null;
      _categoryError = _selectedCategory == null ? 'Select a category' : null;
      _amountError = _amountCtrl.text.trim().isEmpty
          ? 'Amount is required'
          : double.tryParse(_amountCtrl.text.trim()) == null
          ? 'Enter a valid number'
          : null;
    });
    return _vendorError == null &&
        _categoryError == null &&
        _amountError == null;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expensesDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _expensesDate = picked);
  }

  Future<void> _submit() async {
    if (!_validate()) return;
    setState(() => _isLoading = true);

    final request = AddWaterExpenseRequest(
      expensesDate: _expensesDate,
      expenseCategoryId: _selectedCategory!.id,
      expenseCategoryName: _selectedCategory!.name,
      amount: double.parse(_amountCtrl.text.trim()),
      paymentMethod: _method,
      vendorName: _vendorCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
    );

    final repo = ref.read(waterExpenseRepositoryProvider);
    final result = await repo.addWaterExpense(request);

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
          'Expense added successfully',
          icon: Icons.check_circle_outline_rounded,
          backgroundColor: Colors.green.shade600,
        );
        ref.read(waterExpenseNotifierProvider.notifier).refresh();
        context.pop(true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final categoriesAsync = ref.watch(waterExpenseCategoryNotifierProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Add Water Expense',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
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
            _SectionLabel(label: 'Expense Details', theme: theme),
            const SizedBox(height: 12),
            categoriesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(minHeight: 2),
              ),
              error: (err, _) => Text(
                'Could not load expense categories',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.red),
              ),
              data: (page) {
                return DropdownButtonFormField<WaterExpenseCategoryModel>(
                  initialValue: _selectedCategory,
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
                    errorText: _categoryError,
                    hintText: 'Select expense category',
                  ),
                  items: page.items.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category.name),
                    );
                  }).toList(),
                  onChanged: (category) {
                    setState(() {
                      _selectedCategory = category;
                      _categoryError = null;
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 14),
            AppInput(
              label: 'Vendor Name',
              hintText: 'e.g. Himalayan Fuel Station',
              controller: _vendorCtrl,
              errorText: _vendorError,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_vendorError != null) setState(() => _vendorError = null);
              },
            ),
            const SizedBox(height: 14),
            AppInput(
              label: 'Amount',
              hintText: 'e.g. 1500',
              controller: _amountCtrl,
              errorText: _amountError,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                if (_amountError != null) setState(() => _amountError = null);
              },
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
                      '${_expensesDate.day}/${_expensesDate.month}/${_expensesDate.year}',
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
            _SectionLabel(label: 'Description', theme: theme),
            const SizedBox(height: 12),
            AppInput(
              label: 'Description (optional)',
              hintText: 'Any additional notes',
              controller: _descriptionCtrl,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 36),
            AppButton(
              label: 'Save Expense',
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
