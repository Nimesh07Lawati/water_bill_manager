// lib/app/comitee/presentation/admin_add_water_payment_page.dart

import 'dart:async';
import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/water_payment/data/add_water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/water_payment/data/water_payment_repo.dart';
import 'package:water_bill_manager/app/employee/data/model/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/data/repo/household_repo.dart';

class AdminAddWaterPaymentPage extends ConsumerStatefulWidget {
  const AdminAddWaterPaymentPage({super.key});

  @override
  ConsumerState<AdminAddWaterPaymentPage> createState() =>
      _AdminAddWaterPaymentPageState();
}

class _AdminAddWaterPaymentPageState
    extends ConsumerState<AdminAddWaterPaymentPage> {
  final _consumerSearchCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  DateTime _paymentDate = DateTime.now();

  HouseholdItem? _selectedHousehold;
  List<HouseholdItem> _searchResults = [];
  bool _isSearching = false;
  Timer? _debounce;

  String? _consumerError;
  String? _amountError;
  bool _isLoading = false;

  @override
  void dispose() {
    _consumerSearchCtrl.dispose();
    _amountCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (_selectedHousehold != null) {
      setState(() => _selectedHousehold = null); // typing invalidates selection
    }
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      setState(() => _isSearching = true);
      final repo = ref.read(householdRepositoryProvider);
      final result = await repo.getHouseholdList(
        pageSize: 10,
        search: query.trim(),
      );
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _searchResults = result.fold((_) => [], (data) => data.items);
      });
    });
  }

  void _selectHousehold(HouseholdItem item) {
    setState(() {
      _selectedHousehold = item;
      _consumerSearchCtrl.text = '${item.consumerName} (${item.meterNumber})';
      _searchResults = [];
      _consumerError = null;
    });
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
      houseHoldId: _selectedHousehold!.id,
      paymentDate: _paymentDate,
      paidAmount: double.parse(_amountCtrl.text.trim()),
    );

    final repo = ref.read(waterPaymentRepositoryProvider);
    final result = await repo.addWaterPayment(request);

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
              label: 'Search consumer / meter no.',
              hintText: 'e.g. Sita Sharma or WB-001',
              controller: _consumerSearchCtrl,
              errorText: _consumerError,
              onChanged: _onSearchChanged,
            ),
            if (_isSearching)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(minHeight: 2),
              ),
            if (_searchResults.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  children: _searchResults.map((item) {
                    return ListTile(
                      dense: true,
                      title: Text(item.consumerName),
                      subtitle: Text(item.meterNumber),
                      onTap: () => _selectHousehold(item),
                    );
                  }).toList(),
                ),
              ),
            if (_selectedHousehold != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Chip(
                  avatar: const Icon(
                    Icons.check_circle_rounded,
                    size: 16,
                    color: Colors.green,
                  ),
                  label: Text('Selected: ${_selectedHousehold!.consumerName}'),
                  onDeleted: () => setState(() {
                    _selectedHousehold = null;
                    _consumerSearchCtrl.clear();
                  }),
                ),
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
