import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/employee/data/model/meter_reading_model.dart';

class AddMeterReadingPage extends ConsumerStatefulWidget {
  const AddMeterReadingPage({super.key});

  @override
  ConsumerState<AddMeterReadingPage> createState() =>
      _AddMeterReadingPageState();
}

class _AddMeterReadingPageState extends ConsumerState<AddMeterReadingPage> {
  final _meterCtrl = TextEditingController();
  final _currentReadingCtrl = TextEditingController();
  final _readingDateCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String? _meterError;
  String? _readingError;
  String? _dateError;

  bool _isLoading = false;

  @override
  void dispose() {
    _meterCtrl.dispose();
    _currentReadingCtrl.dispose();
    _readingDateCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  bool _validate(AppStrings s) {
    setState(() {
      _meterError = _meterCtrl.text.trim().isEmpty ? s.fieldRequired : null;
      _readingError = _currentReadingCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : double.tryParse(_currentReadingCtrl.text.trim()) == null
          ? s.enterValidNumber
          : null;
      _dateError = _readingDateCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : null;
    });
    return [_meterError, _readingError, _dateError].every((e) => e == null);
  }

  Future<void> _submit(AppStrings s) async {
    if (!_validate(s)) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));

    final newReading = MeterReadingRequest(
      meterNumber: _meterCtrl.text.trim(),
      currentReading: double.tryParse(_currentReadingCtrl.text.trim()) ?? 0,
      readingDate: _readingDateCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    if (mounted) {
      setState(() => _isLoading = false);
      context.pop(newReading);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        title: Text("add meter reading".toUpperCase()),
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
            /// ── Header card ──────────────────────────────────────────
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
                      Icons.speed_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "add meter reading".toUpperCase(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "fill in reading details".toUpperCase(),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            /// ── Section: Meter Info ───────────────────────────────────
            _SectionLabel(label: "Meter Details"),
            const SizedBox(height: 12),

            AppInput(
              label: s.meterNumber,
              hintText: 'e.g. MTR-JAL-Ashadh-0002',
              controller: _meterCtrl,
              errorText: _meterError,
              onChanged: (_) {
                if (_meterError != null) setState(() => _meterError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: "Current Reading",
              hintText: 'e.g. 1245',
              controller: _currentReadingCtrl,
              errorText: _readingError,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                if (_readingError != null) setState(() => _readingError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: "Reading Date",
              hintText: 'e.g. 2083.07.08',
              controller: _readingDateCtrl,
              errorText: _dateError,
              onChanged: (_) {
                if (_dateError != null) setState(() => _dateError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: "Notes",
              hintText: 'e.g. meter partially obstructed',
              controller: _notesCtrl,
              textCapitalization: TextCapitalization.sentences,
            ),

            const SizedBox(height: 36),

            /// ── Submit Button ─────────────────────────────────────────
            AppButton(
              label: "save reading".toUpperCase(),
              isLoading: _isLoading,
              onPressed: () => _submit(s),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section Label ─────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
