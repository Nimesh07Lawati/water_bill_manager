// lib/app/comitee/features/payment/presentation/add_water_payment_page.dart

import 'package:water_bill_manager/app/app_core/widgets/form_app_bar.dart';
import 'package:water_bill_manager/app/app_core/extension/failure_extensions.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/add_water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_repo.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/house_hold_list_provider.dart';

import '../../../../app_core/constants/enums/payment_methods.dart';

class EmployeeAddWaterPayemntPage extends ConsumerStatefulWidget {
  const EmployeeAddWaterPayemntPage({super.key});

  @override
  ConsumerState<EmployeeAddWaterPayemntPage> createState() =>
      _EmployeeAddWaterPayemtnState();
}

class _EmployeeAddWaterPayemtnState
    extends ConsumerState<EmployeeAddWaterPayemntPage> {
  final _amountCtrl = TextEditingController();
  NepaliDateTime _paymentDate = NepaliDateTime.now();
  PaymentMethod _selectedPaymentMethod = PaymentMethod.cash;

  HouseholdItem? _selectedHousehold;

  String? _consumerError;
  String? _amountError;
  bool _isLoading = false;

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
      _amountError = _amountCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : double.tryParse(_amountCtrl.text.trim()) == null
          ? s.enterValidNumber
          : null;
    });
    return [_consumerError, _amountError].every((e) => e == null);
  }

  /// The committee works in BS, so this is the Nepali calendar even though
  /// the API stores the date in AD — [_submit] converts on the way out.
  ///
  /// The picker is handed the app's locale, so its month names and digits
  /// follow the language pill rather than staying English.
  Future<void> _pickDate() async {
    final picked = await showNepaliDatePicker(
      context: context,
      initialDate: _paymentDate,
      firstDate: NepaliDateTime(2070, 1, 1),
      lastDate: NepaliDateTime.now(),
      initialDatePickerMode: DatePickerMode.day,
      locale: ref.read(localeProvider),
    );
    if (picked != null) setState(() => _paymentDate = picked);
  }

  Future<void> _submit(AppStrings s) async {
    if (!_validate(s)) return;

    setState(() => _isLoading = true);

    final request = AddWaterPaymentRequest(
      houseHoldId: _selectedHousehold!.id,
      consumerName: _selectedHousehold!.consumerName,
      // AddWaterPayment stores Gregorian — the BS value the user picked
      // is converted here, at the one point it leaves the screen.
      paymentDate: _paymentDate.toDateTime(),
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
        ref.read(activityNotifierProvider.notifier).refresh();
        context.pop(true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: const FormAppBar('Add Water Payment'),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 20 + bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(
              icon: Icons.person_outline_rounded,
              title: 'Consumer',
              subtitle: 'Who is this payment for?',
              theme: theme,
            ),
            const SizedBox(height: 12),
            _ConsumerPickerField(
              household: _selectedHousehold,
              errorText: _consumerError,
              onTap: _openHouseholdPicker,
              theme: theme,
            ),

            const SizedBox(height: 28),
            _SectionHeader(
              icon: Icons.payments_outlined,
              title: 'Payment Details',
              subtitle: 'Amount, date and method',
              theme: theme,
            ),
            const SizedBox(height: 12),
            AppInput(
              label: 'Amount Paid',
              hintText: 'Enter paid amount',
              controller: _amountCtrl,
              errorText: _amountError,
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Icons.currency_rupee_rounded),
              onChanged: (_) {
                if (_amountError != null) setState(() => _amountError = null);
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Payment Date',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            _DatePickerField(
              date: _paymentDate,
              onTap: _pickDate,
              theme: theme,
            ),

            const SizedBox(height: 16),
            Text(
              'Payment Method',
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            _PaymentMethodSelector(
              selected: _selectedPaymentMethod,
              onSelected: (m) => setState(() => _selectedPaymentMethod = m),
              theme: theme,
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

// ── Section header ────────────────────────────────────────────────────────────
// Icon badge + title/subtitle — matches the pattern used on the home page.

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.theme,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: theme.colorScheme.primary, size: 18),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ── Consumer picker field ────────────────────────────────────────────────────

class _ConsumerPickerField extends StatelessWidget {
  const _ConsumerPickerField({
    required this.household,
    required this.onTap,
    required this.theme,
    this.errorText,
  });

  final HouseholdItem? household;
  final String? errorText;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    final isSelected = household != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: hasError
                    ? theme.colorScheme.error
                    : theme.colorScheme.outline.withValues(alpha: 0.15),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isSelected
                        ? Text(
                            household!.consumerName.isNotEmpty
                                ? household!.consumerName
                                      .substring(0, 1)
                                      .toUpperCase()
                                : '?',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : Icon(
                            Icons.person_search_rounded,
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: isSelected
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              household!.consumerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              household!.meterNumber,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.55,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Text(
                          'Select consumer / meter no.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            errorText!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

// ── Date picker field ─────────────────────────────────────────────────────────

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.date,
    required this.onTap,
    required this.theme,
  });

  final NepaliDateTime date;
  final VoidCallback onTap;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.15),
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
            // YYYY-MM-DD, matching how every other BS date in the app is
            // written — bill dates, reading dates, the payments list.
            Text(
              '${date.year}-'
              '${date.month.toString().padLeft(2, '0')}-'
              '${date.day.toString().padLeft(2, '0')}',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Payment method selector ──────────────────────────────────────────────────
// Chip-style picker instead of a plain dropdown.

class _PaymentMethodSelector extends StatelessWidget {
  const _PaymentMethodSelector({
    required this.selected,
    required this.onSelected,
    required this.theme,
  });

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onSelected;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: PaymentMethod.values.map((method) {
        final isSelected = method == selected;
        final label = method.name[0].toUpperCase() + method.name.substring(1);

        return GestureDetector(
          onTap: () => onSelected(method),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outline.withValues(alpha: 0.15),
              ),
            ),
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
        );
      }).toList(),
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
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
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
                        return InkWell(
                          onTap: () => Navigator.of(context).pop(item),
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      item.consumerName.isNotEmpty
                                          ? item.consumerName
                                                .substring(0, 1)
                                                .toUpperCase()
                                          : '?',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.consumerName,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      Text(
                                        '${item.meterNumber} • Ward ${item.wardNumber}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme.colorScheme.onSurface
                                                  .withValues(alpha: 0.55),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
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
