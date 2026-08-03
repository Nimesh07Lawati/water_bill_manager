import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';

/// NOTE: field set assumed — swap `ConsumerModel`/fields for your actual
/// receipt model, and adjust the rate/amount calc to your real billing logic.
class AdminAddWaterReceiptPage extends ConsumerStatefulWidget {
  const AdminAddWaterReceiptPage({super.key});

  @override
  ConsumerState<AdminAddWaterReceiptPage> createState() =>
      _AdminAddWaterReceiptPageState();
}

class _AdminAddWaterReceiptPageState
    extends ConsumerState<AdminAddWaterReceiptPage> {
  final _consumerCtrl = TextEditingController();
  final _prevReadingCtrl = TextEditingController();
  final _currReadingCtrl = TextEditingController();
  final _rateCtrl = TextEditingController(text: '0');
  DateTime _readingDate = DateTime.now();

  String? _consumerError;
  String? _prevReadingError;
  String? _currReadingError;
  String? _rateError;

  bool _isLoading = false;

  double get _units {
    final prev = double.tryParse(_prevReadingCtrl.text.trim()) ?? 0;
    final curr = double.tryParse(_currReadingCtrl.text.trim()) ?? 0;
    final diff = curr - prev;
    return diff > 0 ? diff : 0;
  }

  double get _amount {
    final rate = double.tryParse(_rateCtrl.text.trim()) ?? 0;
    return _units * rate;
  }

  @override
  void dispose() {
    _consumerCtrl.dispose();
    _prevReadingCtrl.dispose();
    _currReadingCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  bool _validate(AppStrings s) {
    setState(() {
      _consumerError = _consumerCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : null;
      _prevReadingError = _prevReadingCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : double.tryParse(_prevReadingCtrl.text.trim()) == null
          ? s.enterValidNumber
          : null;
      _currReadingError = _currReadingCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : double.tryParse(_currReadingCtrl.text.trim()) == null
          ? s.enterValidNumber
          : null;
      _rateError = _rateCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : double.tryParse(_rateCtrl.text.trim()) == null
          ? s.enterValidNumber
          : null;
    });
    return [
      _consumerError,
      _prevReadingError,
      _currReadingError,
      _rateError,
    ].every((e) => e == null);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _readingDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _readingDate = picked);
  }

  Future<void> _submit(AppStrings s) async {
    if (!_validate(s)) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));

    // TODO: build & save your receipt model here (replace map with real model)
    final newReceipt = {
      'consumer': _consumerCtrl.text.trim(),
      'previousReading': _prevReadingCtrl.text.trim(),
      'currentReading': _currReadingCtrl.text.trim(),
      'unitsConsumed': _units,
      'rate': _rateCtrl.text.trim(),
      'amount': _amount,
      'readingDate': _readingDate,
    };

    if (mounted) {
      setState(() => _isLoading = false);
      context.pop(newReceipt);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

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
                          'Record a meter reading and generate a bill',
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
            _SectionLabel(label: 'Reading Details', theme: theme),
            const SizedBox(height: 12),
            AppInput(
              label: 'Previous Reading',
              hintText: 'e.g. 120',
              controller: _prevReadingCtrl,
              errorText: _prevReadingError,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                setState(() => _prevReadingError = null);
              },
            ),
            const SizedBox(height: 14),
            AppInput(
              label: 'Current Reading',
              hintText: 'e.g. 145',
              controller: _currReadingCtrl,
              errorText: _currReadingError,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                setState(() => _currReadingError = null);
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
                      '${_readingDate.day}/${_readingDate.month}/${_readingDate.year}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            _SectionLabel(label: 'Billing', theme: theme),
            const SizedBox(height: 12),
            AppInput(
              label: 'Rate per Unit',
              hintText: 'e.g. 25',
              controller: _rateCtrl,
              errorText: _rateError,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                setState(() => _rateError = null);
              },
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Units Consumed', style: theme.textTheme.bodySmall),
                      Text(
                        _units.toStringAsFixed(2),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Amount Due', style: theme.textTheme.bodySmall),
                      Text(
                        _amount.toStringAsFixed(2),
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),
            AppButton(
              label: 'Save Receipt',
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
