import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
// update path
import 'package:water_bill_manager/app/employee/data/model/meter_reading_list_model.dart'; // update path
import 'package:water_bill_manager/app/employee/data/model/meter_reading_model.dart';
import 'package:water_bill_manager/app/employee/data/repo/household_repo.dart';
import 'package:water_bill_manager/app/employee/data/repo/meter_reading_repo.dart';
import 'package:water_bill_manager/app/employee/presentation/notifiers/meter_reading_list_provider.dart';

// TODO: replace with your actual auth/session provider that exposes the
// currently logged-in staff member's id.
final currentStaffIdProvider = Provider<String>((ref) => '');

class MeterReadingList extends ConsumerStatefulWidget {
  const MeterReadingList({super.key, required this.householdId});

  final String householdId;

  @override
  ConsumerState<MeterReadingList> createState() => _MeterReadingListState();
}

class _MeterReadingListState extends ConsumerState<MeterReadingList> {
  final _currentReadingCtrl = TextEditingController();
  bool _isSubmitting = false;
  String? _currentReadingError;

  // Populated once the previous reading loads.
  MeterReadingItem? _previousRecord;
  late NepaliDateTime _readingDate;

  @override
  void initState() {
    super.initState();
    _readingDate = NepaliDateTime.now();
    _currentReadingCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _currentReadingCtrl.dispose();
    super.dispose();
  }

  String _formatBs(NepaliDateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  double get _newCurrentReading =>
      double.tryParse(_currentReadingCtrl.text.trim()) ?? 0;

  double get _previousReadingValue => _previousRecord?.currentReading ?? 0;

  double get _consumption {
    final diff = _newCurrentReading - _previousReadingValue;
    return diff > 0 ? diff : 0;
  }

  /// Per-unit rate inferred from the last recorded reading. Swap this out
  /// if you have a real tariff/rate source elsewhere in the app.
  double get _ratePerUnit {
    final prev = _previousRecord;
    if (prev == null || prev.consumptions <= 0) return 0;
    return prev.amount / prev.consumptions;
  }

  double get _amount => _consumption * _ratePerUnit;

  bool _validate() {
    setState(() {
      _currentReadingError = _currentReadingCtrl.text.trim().isEmpty
          ? 'Current reading is required'
          : double.tryParse(_currentReadingCtrl.text.trim()) == null
          ? 'Enter a valid number'
          : _newCurrentReading < _previousReadingValue
          ? 'Current reading cannot be less than previous'
          : null;
    });
    return _currentReadingError == null;
  }

  Future<void> _submit() async {
    if (!_validate()) return;

    setState(() => _isSubmitting = true);

    final request = AddMeterReadingRequest(
      householdId: widget.householdId,
      staffId: ref.read(currentStaffIdProvider),
      previousReading: _previousReadingValue,
      currentReading: _newCurrentReading,
      consumptions: _consumption,
      readingDate: _formatBs(_readingDate),
      amount: _amount,
    );

    final result = await ref
        .read(meterReadingRepositoryProvider)
        .addMeterReading(request);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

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
          'Meter reading recorded successfully',
          icon: Icons.check_circle_outline_rounded,
          backgroundColor: Colors.green.shade600,
        );
        // Refresh so the read-only fields reflect the newly submitted reading.
        ref.invalidate(meterReadingByHouseholdProvider(widget.householdId));
        context.pop(request);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reading = ref.watch(
      meterReadingByHouseholdProvider(widget.householdId),
    );
    final household = ref.watch(householdByIdProvider(widget.householdId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Meter Reading'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: reading.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 40,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    error is Failure
                        ? error.message
                        : 'No previous reading found for this household',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => ref.invalidate(
                      meterReadingByHouseholdProvider(widget.householdId),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
          data: (item) {
            // Keep the fetched record around for the getters above.
            _previousRecord = item;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppInput(
                    label: 'Household Name',
                    readOnly: true,
                    controller: TextEditingController(
                      text: household.when(
                        data: (item) => item?.consumerName ?? 'Unknown',
                        loading: () => 'Loading...',
                        error: (_, _) => 'Unknown',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  AppInput(
                    label: 'Previous Reading',
                    readOnly: true,
                    controller: TextEditingController(
                      text: _previousReadingValue.toStringAsFixed(0),
                    ),
                  ),
                  const SizedBox(height: 16),

                  AppInput(
                    label: 'Current Reading',
                    hintText: 'Enter the new meter reading',
                    controller: _currentReadingCtrl,
                    errorText: _currentReadingError,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.done,
                  ),
                  const SizedBox(height: 16),

                  AppInput(
                    label: 'Consumption',
                    readOnly: true,
                    controller: TextEditingController(
                      text: _consumption.toStringAsFixed(0),
                    ),
                  ),
                  const SizedBox(height: 16),

                  AppInput(
                    label: 'Reading Date (B.S.)',
                    readOnly: true,
                    controller: TextEditingController(
                      text: _formatBs(_readingDate),
                    ),
                    suffixIcon: const Icon(Icons.calendar_month_rounded),
                  ),
                  const SizedBox(height: 16),

                  AppInput(
                    label: 'Amount',
                    readOnly: true,
                    controller: TextEditingController(
                      text: _amount.toStringAsFixed(2),
                    ),
                  ),
                  const SizedBox(height: 32),

                  AppButton(
                    label: 'Submit Reading',
                    isLoading: _isSubmitting,
                    onPressed: _submit,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
