import 'dart:math' as math;

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/widgets/app_dropdown.dart';
import 'package:water_bill_manager/app/app_core/widgets/form_app_bar.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/data_source/staff_repo.dart'; // update path
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart'; // update path
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_repo.dart'; // update path
import 'package:water_bill_manager/app/employee/features/household/data/water_rate_slab_band_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_rate_slab_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/meter_reading_prefill.dart';

class AddMeterReadingPage extends ConsumerStatefulWidget {
  const AddMeterReadingPage({super.key, this.prefill});

  /// When set (arrived here via QR scan), the household is pre-selected
  /// and locked, the previous reading is pre-filled from the last
  /// recorded reading for that household, and — when resolvable — the
  /// staff who took that last reading is pre-selected and locked too.
  final MeterReadingPrefill? prefill;

  @override
  ConsumerState<AddMeterReadingPage> createState() =>
      _AddMeterReadingPageState();
}

class _AddMeterReadingPageState extends ConsumerState<AddMeterReadingPage> {
  final _previousReadingCtrl = TextEditingController();
  final _currentReadingCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _readingDateCtrl = TextEditingController();

  HouseholdItem? _selectedHousehold;
  StaffModel? _selectedStaff;
  WaterRateSlab? _selectedRateSlab;
  NepaliDateTime? _readingDate;

  /// Bands of the selected slab, ascending. Empty until one is picked.
  List<WaterRateSlabBand> _bands = const [];
  bool _isLoadingBands = false;
  String? _bandsError;

  /// True while the base rate and previous reading are being fetched for a
  /// manually picked household.
  bool _isLoadingRate = false;

  String? _householdError;
  String? _staffError;
  String? _previousReadingError;
  String? _currentReadingError;
  String? _amountError;
  String? _readingDateError;

  bool _isSubmitting = false;

  /// True when the household came in pre-locked from a QR scan — the
  /// picker is disabled and previous reading is read-only in that case.
  bool get _householdLocked => widget.prefill != null;

  /// True when a staff member was successfully resolved from the QR
  /// scan (via the last meter reading's staffId) — the picker is
  /// disabled in that case. If resolution failed (e.g. not found in
  /// the fetched staff page), this stays false and the field remains
  /// a normal selectable picker.
  bool get _staffLocked => widget.prefill?.staff != null;

  double get _consumption {
    final prev = double.tryParse(_previousReadingCtrl.text.trim()) ?? 0;
    final curr = double.tryParse(_currentReadingCtrl.text.trim()) ?? 0;
    final diff = curr - prev;
    return diff > 0 ? diff : 0;
  }

  /// The household's base rate, from the QR prefill or fetched when a
  /// household is picked by hand.
  ///
  /// A well-formed slab prices every unit from 1 upward, so this is only a
  /// fallback: it covers units beneath a slab whose first band starts above
  /// 1 — older slabs on the server begin at 11 or 51 — and prices the whole
  /// reading when no slab is picked at all.
  double? _amountPerUnit;

  @override
  void initState() {
    super.initState();
    _previousReadingCtrl.addListener(_recalculateAmount);
    _currentReadingCtrl.addListener(_recalculateAmount);

    final prefill = widget.prefill;
    if (prefill != null) {
      _selectedHousehold = prefill.household;
      _previousReadingCtrl.text = prefill.previousReading.toStringAsFixed(0);
      _amountPerUnit = prefill.amountPerUnit;
      _selectedStaff = prefill.staff;
      // Not awaited: the form is usable while the slab list resolves, and
      // the slab only affects the amount, which reprices once it lands.
      _applyRateSlabId(prefill.waterRateSlabId);
    }
  }

  /// Selects the slab the server says this household is on, then loads its
  /// bands so the amount prices itself without anyone opening the dropdown.
  ///
  /// The id has to be resolved against the slab list because the dropdown
  /// holds [WaterRateSlab] objects, not ids. An id matching nothing — a slab
  /// retired since the household was registered — leaves the field empty for
  /// the reader to set, rather than failing the form.
  Future<void> _applyRateSlabId(String slabId) async {
    if (slabId.isEmpty) return;

    final List<WaterRateSlab> slabs;
    try {
      slabs = await ref.read(waterRateSlabsProvider.future);
    } catch (_) {
      // The dropdown renders its own load error; nothing to add here.
      return;
    }
    if (!mounted) return;

    // The reader may have picked a slab by hand while the list was in
    // flight. Their choice outranks the server's.
    if (_selectedRateSlab != null) return;

    WaterRateSlab? match;
    for (final slab in slabs) {
      if (slab.id == slabId) {
        match = slab;
        break;
      }
    }
    if (match == null) return;

    setState(() => _selectedRateSlab = match);
    await _loadBands(match);
  }

  /// Prices [_consumption] against the selected slab.
  ///
  /// The ladder is progressive: band 1 (starting at unit 1 with an upper
  /// limit) is a flat minimum charge — e.g. Rs. 100 or Rs. 50 for the first
  /// 18 units, whatever the API sets as its rate — and each later band
  /// charges only the units that fall inside it at its per-unit rate.
  /// The API does not currently send an `isFlat` flag, so band 1 is treated
  /// as the flat minimum directly from the slab definition.
  ///
  /// Where an older slab starts above unit 1, the units beneath it fall back
  /// to the household's base rate rather than going unpriced. With no slab
  /// picked this falls back to base rate times every unit.
  List<_ChargeLine> _chargeLines() {
    final units = _consumption;
    if (units <= 0) return const [];

    final baseRate = _amountPerUnit;

    if (_bands.isEmpty) {
      if (baseRate == null) return const [];
      return [
        _ChargeLine(
          label: '${_unitText(units)} × ${_rateText(baseRate)}',
          units: units,
          rate: baseRate,
        ),
      ];
    }

    final sortedBands = [..._bands]
      ..sort((a, b) => a.fromUnit.compareTo(b.fromUnit));
    final lines = <_ChargeLine>[];

    // Everything below the first band's threshold, at the base rate.
    final firstFrom = sortedBands.first.fromUnit;
    final baseUnits = math.min(units, (firstFrom - 1).toDouble());
    if (baseUnits > 0 && baseRate != null) {
      lines.add(
        _ChargeLine(
          label:
              'Units 1–${firstFrom - 1} (outside slab) × '
              '${_rateText(baseRate)}',
          units: baseUnits,
          rate: baseRate,
        ),
      );
    }

    for (final band in sortedBands) {
      final isFlatMinimum =
          band.slabNumber == 1 && band.fromUnit <= 1 && !band.isOpenEnded;
      if (!isFlatMinimum && units < band.fromUnit) break;

      if (isFlatMinimum) {
        lines.add(
          _ChargeLine(
            label: '${band.fromUnit}–${band.toUnit} units (minimum charge)',
            units: math.min(units, band.toUnit!.toDouble()),
            rate: band.ratePerUnit,
            isFlat: true,
          ),
        );
        continue;
      }

      // An open-ended top band runs to whatever the meter read.
      final top = math.min(units, band.toUnit?.toDouble() ?? units);
      final unitsInBand = top - (band.fromUnit - 1);
      if (unitsInBand <= 0) continue;

      final range = band.isOpenEnded
          ? '${band.fromUnit}+'
          : '${band.fromUnit}–${band.toUnit}';
      lines.add(
        _ChargeLine(
          label: '$range units × ${_rateText(band.ratePerUnit)}',
          units: unitsInBand,
          rate: band.ratePerUnit,
        ),
      );
    }

    return lines;
  }

  double get _computedAmount =>
      _chargeLines().fold<double>(0, (sum, line) => sum + line.amount);

  void _recalculateAmount() {
    setState(() {
      final lines = _chargeLines();
      if (lines.isEmpty) return;
      _amountCtrl.text = _computedAmount.toStringAsFixed(2);
      _amountError = null;
    });
  }

  String _unitText(double units) =>
      units == units.roundToDouble() ? '${units.toInt()}' : units.toString();

  String _rateText(double rate) => rate == rate.roundToDouble()
      ? '${rate.toInt()}'
      : rate.toStringAsFixed(2);

  /// Loads the bands of the chosen slab, then reprices.
  Future<void> _loadBands(WaterRateSlab slab) async {
    setState(() {
      _isLoadingBands = true;
      _bandsError = null;
      _bands = const [];
    });

    try {
      final bands = await ref.read(waterRateSlabBandsProvider(slab.id).future);
      if (!mounted) return;
      setState(() {
        _bands = bands;
        _isLoadingBands = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingBands = false;
        _bandsError = 'Could not load the rates for this slab.';
      });
    }
    _recalculateAmount();
  }

  /// Fetches the base rate (and previous reading) for a household picked by
  /// hand. The QR path already arrives with both.
  Future<void> _loadHouseholdRate(String householdId) async {
    setState(() => _isLoadingRate = true);

    try {
      final details = await ref.read(
        transactionDetailsByHouseholdProvider(householdId).future,
      );
      if (!mounted) return;
      setState(() {
        _isLoadingRate = false;
        _amountPerUnit = details.amountPerUnit > 0
            ? details.amountPerUnit
            : null;
        if (_previousReadingCtrl.text.trim().isEmpty) {
          _previousReadingCtrl.text = details.previousReading.toStringAsFixed(
            0,
          );
        }
      });
      // The same lookup reports the household's slab, so a household picked
      // by hand pre-fills it exactly as a scanned one does.
      await _applyRateSlabId(details.waterRateSlabId);
    } catch (_) {
      // A household with no prior transaction is normal — leave the rate
      // unset and let the amount be entered by hand.
      if (!mounted) return;
      setState(() => _isLoadingRate = false);
    }
    _recalculateAmount();
  }

  @override
  void dispose() {
    _previousReadingCtrl.dispose();
    _currentReadingCtrl.dispose();
    _amountCtrl.dispose();
    _readingDateCtrl.dispose();
    super.dispose();
  }

  String _formatBs(NepaliDateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickReadingDate() async {
    final now = NepaliDateTime.now();
    final picked = await showNepaliDatePicker(
      context: context,
      initialDate: _readingDate ?? now,
      firstDate: NepaliDateTime(1970, 1, 1),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.day,
    );
    if (picked != null) {
      setState(() {
        _readingDate = picked;
        _readingDateCtrl.text = _formatBs(picked);
        _readingDateError = null;
      });
    }
  }

  Future<void> _onHouseholdSelected(HouseholdItem? result) async {
    if (result == null || result == _selectedHousehold) return;

    setState(() {
      _selectedHousehold = result;
      _householdError = null;
      // A slab belongs to the household it was filled in for. Clearing it
      // lets the new household's own slab apply — without this, switching
      // households keeps the previous one's ladder and prices the reading
      // against rates that were never theirs.
      _selectedRateSlab = null;
      _bands = const [];
      _bandsError = null;
    });
    await _loadHouseholdRate(result.id);
  }

  bool _validate() {
    setState(() {
      _householdError = _selectedHousehold == null
          ? 'Select a household'
          : null;
      _staffError = _selectedStaff == null ? 'Select a staff member' : null;
      _previousReadingError = _previousReadingCtrl.text.trim().isEmpty
          ? 'Previous reading is required'
          : double.tryParse(_previousReadingCtrl.text.trim()) == null
          ? 'Enter a valid number'
          : null;
      _currentReadingError = _currentReadingCtrl.text.trim().isEmpty
          ? 'Current reading is required'
          : double.tryParse(_currentReadingCtrl.text.trim()) == null
          ? 'Enter a valid number'
          : (double.tryParse(_currentReadingCtrl.text.trim()) ?? 0) <
                (double.tryParse(_previousReadingCtrl.text.trim()) ?? 0)
          ? 'Current reading cannot be less than previous'
          : null;
      _amountError = _amountCtrl.text.trim().isEmpty
          ? 'Amount is required'
          : double.tryParse(_amountCtrl.text.trim()) == null
          ? 'Enter a valid number'
          : null;
      _readingDateError = _readingDate == null
          ? 'Reading date is required'
          : null;
    });

    return _householdError == null &&
        _staffError == null &&
        _previousReadingError == null &&
        _currentReadingError == null &&
        _amountError == null &&
        _readingDateError == null;
  }

  Future<void> _submit() async {
    if (!_validate()) return;

    setState(() => _isSubmitting = true);

    final request = AddMeterReadingRequest(
      householdId: _selectedHousehold!.id,
      staffId: _selectedStaff!.id, // update field name if StaffModel differs
      previousReading: double.parse(_previousReadingCtrl.text.trim()),
      currentReading: double.parse(_currentReadingCtrl.text.trim()),
      consumptions: _consumption,
      readingDate: _formatBs(_readingDate!),
      amount: double.parse(_amountCtrl.text.trim()),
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
        ref.read(activityNotifierProvider.notifier).refresh();
        context.pop(request);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: const FormAppBar('Add Meter Reading'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ── Household picker ────────────────────────────────────
              Row(
                children: [
                  Text(
                    'Household',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  if (_householdLocked) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.lock_rounded,
                      size: 12,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              // Locked (QR) shows only the scanned household, so the field
              // still renders its name without waiting on — or depending on
              // it appearing in — the options fetch.
              AppOptionsDropdown<HouseholdItem>(
                locked: _householdLocked,
                lockedItem: _selectedHousehold,
                optionsProvider: householdOptionsProvider,
                value: _selectedHousehold,
                hintText: 'Select a household',
                errorText: _householdError,
                prefixIcon: Icon(
                  _householdLocked ? Icons.qr_code_rounded : Icons.home_rounded,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                itemLabel: (h) => '${h.consumerName} • Meter ${h.meterNumber}',
                searchHintText: 'Search name or meter no.',
                searchMatch: (h, query) =>
                    h.consumerName.toLowerCase().contains(query) ||
                    h.meterNumber.toLowerCase().contains(query) ||
                    h.consumerId.toLowerCase().contains(query),
                onChanged: _onHouseholdSelected,
                failureText: 'Could not load households',
              ),
              const SizedBox(height: 16),

              /// ── Staff picker ─────────────────────────────────────────
              Row(
                children: [
                  Text(
                    'Staff',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  if (_staffLocked) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.lock_rounded,
                      size: 12,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              AppOptionsDropdown<StaffModel>(
                locked: _staffLocked,
                lockedItem: _selectedStaff,
                optionsProvider: staffOptionsProvider,
                value: _selectedStaff,
                hintText: 'Select staff',
                errorText: _staffError,
                prefixIcon: Icon(
                  _staffLocked ? Icons.qr_code_rounded : Icons.badge_rounded,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
                itemLabel: (st) => '${st.fullName} • ${st.employeeCode}',
                searchHintText: 'Search name or code',
                searchMatch: (st, query) =>
                    st.fullName.toLowerCase().contains(query) ||
                    st.employeeCode.toLowerCase().contains(query),
                onChanged: (staff) => setState(() {
                  _selectedStaff = staff;
                  _staffError = null;
                }),
                failureText: 'Could not load staff',
              ),
              const SizedBox(height: 16),

              AppInput(
                label: 'Previous Reading',
                hintText: 'Previous Meter Reading',
                controller: _previousReadingCtrl,
                errorText: _previousReadingError,
                readOnly: _householdLocked,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),

              AppInput(
                label: 'Current Reading',
                hintText: 'Current Meter Reading',
                controller: _currentReadingCtrl,
                errorText: _currentReadingError,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),

              /// ── Consumption (auto-calculated, read-only) ─────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Consumption',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                    Text(
                      _consumption.toStringAsFixed(2),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              /// ── Rate slab ────────────────────────────────────────────
              /// The household list API does not return the slab assigned
              /// at registration, so it is picked here. Without one the
              /// amount falls back to base rate × units.
              Consumer(
                builder: (context, ref, _) {
                  final slabsAsync = ref.watch(waterRateSlabsProvider);
                  return slabsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                    error: (error, _) => Text(
                      'Could not load rate slabs: $error',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                    data: (slabs) => AppDropdown<WaterRateSlab>(
                      label: 'Water Rate Slab',
                      hintText: 'Select rate slab',
                      value: _selectedRateSlab,
                      items: slabs,
                      itemLabel: (slab) => slab.name,
                      onChanged: (slab) {
                        setState(() => _selectedRateSlab = slab);
                        if (slab != null) _loadBands(slab);
                      },
                    ),
                  );
                },
              ),
              if (_bandsError != null) ...[
                const SizedBox(height: 6),
                Text(
                  _bandsError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              /// ── How the amount was reached ───────────────────────────
              _AmountBreakdown(
                lines: _chargeLines(),
                total: _computedAmount,
                baseRate: _amountPerUnit,
                isLoading: _isLoadingBands || _isLoadingRate,
              ),
              const SizedBox(height: 16),

              AppInput(
                label: 'Reading Date (B.S.)',
                hintText: 'YYYY-MM-DD',
                readOnly: true,
                onTap: _pickReadingDate,
                controller: _readingDateCtrl,
                errorText: _readingDateError,
                suffixIcon: const Icon(Icons.calendar_month_rounded),
              ),
              const SizedBox(height: 16),

              // Left editable on purpose: the ladder produces the figure,
              // but a reader still needs to override it for a penalty or a
              // correction the slab knows nothing about.
              AppInput(
                label: 'Amount',
                hintText: 'Enter amount',
                controller: _amountCtrl,
                errorText: _amountError,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 32),

              AppButton(
                label: 'Save Reading',
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Amount breakdown ──────────────────────────────────────────────────────────

/// Shows the ladder the amount was built from, step by step.
///
/// Without it the Amount field is a number that appears from nowhere — and
/// a meter reader standing at a house has no way to tell a slab change from
/// a mistyped reading.
class _AmountBreakdown extends StatelessWidget {
  const _AmountBreakdown({
    required this.lines,
    required this.total,
    required this.baseRate,
    required this.isLoading,
  });

  final List<_ChargeLine> lines;
  final double total;
  final double? baseRate;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Widget body;
    if (isLoading) {
      body = const Padding(
        padding: EdgeInsets.symmetric(vertical: 6),
        child: Center(
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    } else if (lines.isEmpty) {
      body = Text(
        baseRate == null
            ? 'No rate for this household yet — enter the amount by hand.'
            : 'Enter the current reading to price it.',
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      line.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    line.amount.toStringAsFixed(2),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.15),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                total.toStringAsFixed(2),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Amount breakdown',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          body,
        ],
      ),
    );
  }
}

// ── Charge line ───────────────────────────────────────────────────────────────

/// One priced step of the ladder: how many units, at what rate (or a flat
/// minimum charge when [isFlat] is true).
class _ChargeLine {
  const _ChargeLine({
    required this.label,
    required this.units,
    required this.rate,
    this.isFlat = false,
  });

  final String label;
  final double units;
  final double rate;
  final bool isFlat;

  double get amount => isFlat ? rate : units * rate;
}
