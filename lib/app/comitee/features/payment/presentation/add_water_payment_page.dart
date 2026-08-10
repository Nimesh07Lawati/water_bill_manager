// lib/app/comitee/features/payment/presentation/add_water_payment_page.dart

import 'package:water_bill_manager/app/app_core/extension/failure_extensions.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/add_water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_repo.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/presentation/notifiers/house_hold_list_provider.dart';
import 'package:water_bill_manager/app/comitee/features/finance/data/water_expense_model.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_notifier.dart';

import '../../../../app_core/constants/enums/payment_methods.dart';

class AdminAddWaterPaymentPage extends ConsumerStatefulWidget {
  const AdminAddWaterPaymentPage({super.key});

  @override
  ConsumerState<AdminAddWaterPaymentPage> createState() =>
      _AdminAddWaterPaymentPageState();
}

class _AdminAddWaterPaymentPageState
    extends ConsumerState<AdminAddWaterPaymentPage> {
  final _amountCtrl = TextEditingController();
  DateTime _paymentDate = DateTime.now();
  PaymentMethod _selectedPaymentMethod = PaymentMethod.cash;

  HouseholdItem? _selectedHousehold;
  WaterExpenseModel? _selectedExpense;

  String? _consumerError;
  String? _expenseError;
  String? _amountError;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(waterExpenseNotifierProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _openHouseholdPicker() async {
    final picked = await showModalBottomSheet<HouseholdItem>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _HouseholdPickerSheet(),
    );
    if (picked != null) {
      setState(() {
        _selectedHousehold = picked;
        _consumerError = null;
      });
    }
  }

  bool _validate(AppStrings s) {
    setState(() {
      _consumerError = _selectedHousehold == null ? 'Select a consumer' : null;
      _expenseError = _selectedExpense == null ? 'Select an expense' : null;
      _amountError = _amountCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : double.tryParse(_amountCtrl.text.trim()) == null
          ? s.enterValidNumber
          : null;
    });
    return [
      _consumerError,
      _expenseError,
      _amountError,
    ].every((e) => e == null);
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

    final request = AddWaterPaymentRequest(
      expensesId: _selectedExpense!.id,
      houseHoldId: _selectedHousehold!.id,
      paymentDate: _paymentDate,
      paidAmount: double.parse(_amountCtrl.text.trim()),
      paymentMethod: _selectedPaymentMethod,
    );

    final repo = ref.read(waterPaymentRepositoryProvider);
    final result = await repo.addWaterPayment(request);

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold(
      (failure) {
        SnackbarService.showTop(
          context,
          failure.displayMessage,
          icon: Icons.error_outline_rounded,
          backgroundColor: Colors.red.shade600,
        );
      },
      (_) {
        SnackbarService.showTop(
          context,
          'Payment added successfully',
          icon: Icons.check_circle_outline_rounded,
          backgroundColor: Colors.green.shade600,
        );
        context.pop(true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final expenseState = ref.watch(waterExpenseNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Water Payment'),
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
            _SectionLabel(label: 'Consumer', theme: theme),
            const SizedBox(height: 12),
            InkWell(
              onTap: _openHouseholdPicker,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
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
                      color: theme.colorScheme.outline.withValues(alpha: 0.12),
                    ),
                  ),
                  errorText: _consumerError,
                  suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
                ),
                child: Text(
                  _selectedHousehold == null
                      ? 'Select consumer / meter no.'
                      : '${_selectedHousehold!.consumerName} (${_selectedHousehold!.meterNumber})',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: _selectedHousehold == null
                        ? theme.colorScheme.onSurface.withValues(alpha: 0.5)
                        : theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
            _SectionLabel(label: 'Expense', theme: theme),
            const SizedBox(height: 12),
            expenseState.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Could not load expenses',
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref
                          .read(waterExpenseNotifierProvider.notifier)
                          .refresh(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (page) {
                return DropdownButtonFormField<WaterExpenseModel>(
                  initialValue: _selectedExpense,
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
                    errorText: _expenseError,
                    hintText: 'Select expense',
                  ),
                  items: page.items
                      .map(
                        (e) => DropdownMenuItem(
                          value: e,
                          child: Text(
                            '${e.category} — ${e.expensesNo}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (e) {
                    setState(() {
                      _selectedExpense = e;
                      _expenseError = null;
                    });
                  },
                );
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

            const SizedBox(height: 14),
            _SectionLabel(label: 'Payment Method', theme: theme),
            const SizedBox(height: 12),
            DropdownButtonFormField<PaymentMethod>(
              initialValue: _selectedPaymentMethod,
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
                    color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                ),
              ),
              items: PaymentMethod.values
                  .map(
                    (m) => DropdownMenuItem(
                      value: m,
                      child: Text(
                        m.name[0].toUpperCase() + m.name.substring(1),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (m) {
                if (m != null) setState(() => _selectedPaymentMethod = m);
              },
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

// ── Household picker sheet ─────────────────────────────────────────────────

class _HouseholdPickerSheet extends ConsumerStatefulWidget {
  const _HouseholdPickerSheet();

  @override
  ConsumerState<_HouseholdPickerSheet> createState() =>
      _HouseholdPickerSheetState();
}

class _HouseholdPickerSheetState extends ConsumerState<_HouseholdPickerSheet> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(householdListProvider.notifier).loadMore();
    }
  }

  Future<void> _onSearchChanged(String value) async {
    await ref
        .read(householdListProvider.notifier)
        .refresh(search: value.trim().isEmpty ? null : value.trim());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(householdListProvider);

    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, controller) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Select Consumer',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search by name, meter no...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: state.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Text(
                      error is Failure
                          ? error.displayMessage
                          : 'Something went wrong',
                    ),
                  ),
                  data: (data) {
                    if (data.items.isEmpty) {
                      return const Center(child: Text('No households found'));
                    }
                    return ListView.separated(
                      controller: _scrollCtrl,
                      itemCount:
                          data.items.length + (data.isLoadingMore ? 1 : 0),
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        if (index >= data.items.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          );
                        }
                        final item = data.items[index];
                        return ListTile(
                          title: Text(item.consumerName),
                          subtitle: Text(
                            '${item.meterNumber} • Ward ${item.wardNumber}',
                          ),
                          onTap: () => Navigator.of(context).pop(item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
