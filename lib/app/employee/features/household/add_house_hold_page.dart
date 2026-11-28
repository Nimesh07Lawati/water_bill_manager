import 'package:water_bill_manager/app/app_core/widgets/app_dropdown.dart';
import 'package:water_bill_manager/app/app_core/widgets/form_app_bar.dart';
import 'package:latlong2/latlong.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/add_house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart'; // update path to wherever you place household_repo.dart
import 'package:water_bill_manager/app/employee/features/household/data/nepal_locations_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_rate_slab_band_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_rate_slab_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_tariff_plan_model.dart';
import 'package:water_bill_manager/app/employee/features/household/pick_location_page.dart'; // update path to wherever you place it

class AddHouseholdPage extends ConsumerStatefulWidget {
  const AddHouseholdPage({super.key});

  @override
  ConsumerState<AddHouseholdPage> createState() => _AddHouseholdPageState();
}

class _AddHouseholdPageState extends ConsumerState<AddHouseholdPage> {
  final _nameCtrl = TextEditingController();
  final _familyMemberCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _vdcCtrl = TextEditingController(text: '0');
  final _wardCtrl = TextEditingController();
  final _toleCtrl = TextEditingController();
  final _registrationDateCtrl = TextEditingController();

  // ── Location selection state (replaces the old text controllers) ────────
  NepalProvince? _selectedProvince;
  NepalDistrict? _selectedDistrict;
  NepalMunicipality? _selectedMunicipality;

  // ── Tariff plan, rate slab + map-picked coordinates ─────────────────────
  WaterTariffPlan? _selectedTariffPlan;
  WaterRateSlab? _selectedRateSlab;
  LatLng? _pickedLocation;

  String? _nameError;
  String? _contactError;
  String? _provinceError;
  String? _districtError;
  String? _municipalityError;
  String? _wardError;
  String? _toleError;
  String? _registrationDateError;
  String? _tariffPlanError;
  String? _rateSlabError;
  String? _locationError;

  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _familyMemberCtrl.dispose();
    _contactCtrl.dispose();
    _emailCtrl.dispose();
    _vdcCtrl.dispose();
    _wardCtrl.dispose();
    _toleCtrl.dispose();
    _registrationDateCtrl.dispose();
    super.dispose();
  }

  bool _validate(AppStrings s) {
    setState(() {
      _nameError = _nameCtrl.text.trim().isEmpty ? s.fieldRequired : null;
      _contactError = _contactCtrl.text.trim().isEmpty ? s.fieldRequired : null;
      _provinceError = _selectedProvince == null ? s.fieldRequired : null;
      _districtError = _selectedDistrict == null ? s.fieldRequired : null;
      _municipalityError = _selectedMunicipality == null
          ? s.fieldRequired
          : null;
      _wardError = _wardCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : int.tryParse(_wardCtrl.text.trim()) == null
          ? s.enterValidNumber
          : null;
      _toleError = _toleCtrl.text.trim().isEmpty ? s.fieldRequired : null;
      _registrationDateError = _registrationDateCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : null;
      _tariffPlanError = _selectedTariffPlan == null ? s.fieldRequired : null;
      _rateSlabError = _selectedRateSlab == null ? s.fieldRequired : null;
      _locationError = _pickedLocation == null ? s.fieldRequired : null;
    });
    return [
      _nameError,
      _contactError,
      _provinceError,
      _districtError,
      _municipalityError,
      _wardError,
      _toleError,
      _registrationDateError,
      _tariffPlanError,
      _rateSlabError,
      _locationError,
    ].every((e) => e == null);
  }

  Future<void> _submit(AppStrings s) async {
    if (!_validate(s)) return;

    setState(() => _isLoading = true);

    final newHousehold = AddHouseholdRequest(
      consumerName: _nameCtrl.text.trim(),
      familyMember: int.tryParse(_familyMemberCtrl.text.trim()) ?? 0,
      contactNumber: _contactCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      provinceId: _selectedProvince?.id ?? 0,
      districtId: _selectedDistrict?.id ?? 0,
      municipalityId: _selectedMunicipality?.id ?? 0,
      vdcId: int.tryParse(_vdcCtrl.text.trim()) ?? 0,
      wardNumber: int.tryParse(_wardCtrl.text.trim()) ?? 0,
      tole: _toleCtrl.text.trim(),
      registrationDate: _registrationDateCtrl.text.trim(),
      waterTariffPlanId: _selectedTariffPlan?.id ?? '',
      waterRateSlabId: _selectedRateSlab?.id ?? '',
      latitude: _pickedLocation?.latitude ?? 0,
      longitude: _pickedLocation?.longitude ?? 0,
    );

    final result = await ref
        .read(householdRepositoryProvider)
        .addHousehold(newHousehold);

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
          '${newHousehold.consumerName} added successfully',
          icon: Icons.check_circle_outline_rounded,
          backgroundColor: Colors.green.shade600,
        );
        context.pop(newHousehold);
      },
    );
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(
        builder: (_) => PickLocationPage(initialLocation: _pickedLocation),
      ),
    );
    if (result != null) {
      setState(() {
        _pickedLocation = result;
        _locationError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final provincesAsync = ref.watch(nepalProvincesProvider);
    final tariffAsync = ref.watch(waterTariffPlansProvider);
    final rateSlabAsync = ref.watch(waterRateSlabsProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: const FormAppBar('Add Household'),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 20 + bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ── Section: Personal Info ────────────────────────────────
            _SectionHeader(
              icon: Icons.person_outline_rounded,
              title: s.personalInformation,
              subtitle: 'Basic details about the consumer',
              theme: theme,
            ),
            const SizedBox(height: 12),

            AppInput(
              label: s.fullName,
              controller: _nameCtrl,
              errorText: _nameError,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'Family Members',
              controller: _familyMemberCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'Phone Number',
              controller: _contactCtrl,
              errorText: _contactError,
              keyboardType: TextInputType.phone,
              onChanged: (_) {
                if (_contactError != null) setState(() => _contactError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'Email',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 28),

            /// ── Section: Location ──────────────────────────────────────
            _SectionHeader(
              icon: Icons.location_on_outlined,
              title: 'Location Details',
              subtitle: 'Where the household is registered',
              theme: theme,
            ),
            const SizedBox(height: 12),

            provincesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Failed to load location data: $error',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
              data: (provinces) {
                final districts =
                    _selectedProvince?.districts ?? const <NepalDistrict>[];
                final municipalities =
                    _selectedDistrict?.municipalities ??
                    const <NepalMunicipality>[];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppDropdown<NepalProvince>(
                      label: 'Province',
                      hintText: 'Select province',
                      errorText: _provinceError,
                      value: _selectedProvince,
                      items: provinces,
                      itemLabel: (province) => province.name,
                      onChanged: (value) {
                        setState(() {
                          _selectedProvince = value;
                          _selectedDistrict = null;
                          _selectedMunicipality = null;
                          _provinceError = null;
                        });
                      },
                    ),
                    const SizedBox(height: 14),

                    AppDropdown<NepalDistrict>(
                      label: 'District',
                      hintText: _selectedProvince == null
                          ? 'Select a province first'
                          : 'Select district',
                      errorText: _districtError,
                      value: _selectedDistrict,
                      items: districts,
                      itemLabel: (district) => district.name,
                      onChanged: _selectedProvince == null
                          ? null
                          : (value) {
                              setState(() {
                                _selectedDistrict = value;
                                _selectedMunicipality = null;
                                _districtError = null;
                              });
                            },
                    ),
                    const SizedBox(height: 14),

                    AppDropdown<NepalMunicipality>(
                      label: 'Municipality',
                      hintText: _selectedDistrict == null
                          ? 'Select a district first'
                          : 'Select municipality',
                      errorText: _municipalityError,
                      value: _selectedMunicipality,
                      items: municipalities,
                      itemLabel: (m) => '${m.name} (${m.type})',
                      onChanged: _selectedDistrict == null
                          ? null
                          : (value) {
                              setState(() {
                                _selectedMunicipality = value;
                                _municipalityError = null;
                              });
                            },
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'Ward Number',
              controller: _wardCtrl,
              errorText: _wardError,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                if (_wardError != null) setState(() => _wardError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'Tole',
              controller: _toleCtrl,
              errorText: _toleError,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_toleError != null) setState(() => _toleError = null);
              },
            ),
            const SizedBox(height: 14),

            // ── Map-picked coordinates ────────────────────────────────
            _LocationPickerField(
              theme: theme,
              location: _pickedLocation,
              hasError: _locationError != null,
              onTap: _pickLocation,
            ),
            if (_locationError != null) ...[
              const SizedBox(height: 6),
              Text(
                _locationError!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],

            const SizedBox(height: 28),

            /// ── Section: Billing ──────────────────────────────────────
            _SectionHeader(
              icon: Icons.receipt_long_outlined,
              title: 'Billing Details',
              subtitle: 'Assign a water tariff plan and rate slab',
              theme: theme,
            ),
            const SizedBox(height: 12),

            tariffAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Failed to load tariff plans: $error',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
              data: (plans) => AppDropdown<WaterTariffPlan>(
                label: 'Water Tariff Plan',
                hintText: 'Select tariff plan',
                errorText: _tariffPlanError,
                value: _selectedTariffPlan,
                items: plans,
                itemLabel: (plan) => plan.name,
                onChanged: (value) => setState(() {
                  _selectedTariffPlan = value;
                  _tariffPlanError = null;
                }),
              ),
            ),
            const SizedBox(height: 14),

            rateSlabAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Failed to load rate slabs: $error',
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
              data: (slabs) => AppDropdown<WaterRateSlab>(
                label: 'Water Rate Slab',
                hintText: 'Select rate slab',
                errorText: _rateSlabError,
                value: _selectedRateSlab,
                items: slabs,
                itemLabel: (slab) => slab.name,
                onChanged: (value) => setState(() {
                  _selectedRateSlab = value;
                  _rateSlabError = null;
                }),
              ),
            ),

            // What the chosen slab actually charges. Slab names carry no
            // rates, so without this the person registering a household is
            // assigning a price ladder they cannot see.
            if (_selectedRateSlab != null) ...[
              const SizedBox(height: 12),
              _RateSlabBands(slabId: _selectedRateSlab!.id),
            ],

            const SizedBox(height: 28),

            /// ── Section: Registration ─────────────────────────────────
            _SectionHeader(
              icon: Icons.event_note_outlined,
              title: 'Registration Details',
              subtitle: 'When was this household registered',
              theme: theme,
            ),
            const SizedBox(height: 12),

            AppInput(
              label: 'Registration Date',
              // The only hint on this form that is not an echo of its label:
              // the field takes a free-typed Bikram Sambat date, and the
              // expected shape is not guessable.
              hintText: 'e.g. 2083.07.08',
              controller: _registrationDateCtrl,
              errorText: _registrationDateError,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                if (_registrationDateError != null) {
                  setState(() => _registrationDateError = null);
                }
              },
            ),

            const SizedBox(height: 36),

            /// ── Submit Button ─────────────────────────────────────────
            AppButton(
              label: 'Save Household',
              isLoading: _isLoading,
              onPressed: () => _submit(s),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Rate slab bands ───────────────────────────────────────────────────────────
// The unit ladder inside the selected slab: which consumption range costs
// what. Read-only — picking the slab is the decision; this only shows it.

class _RateSlabBands extends ConsumerWidget {
  const _RateSlabBands({required this.slabId});

  final String slabId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bandsAsync = ref.watch(waterRateSlabBandsProvider(slabId));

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
      child: bandsAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
        error: (error, _) => Row(
          children: [
            Expanded(
              child: Text(
                'Could not load the rates for this slab.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
            TextButton(
              onPressed: () =>
                  ref.invalidate(waterRateSlabBandsProvider(slabId)),
              child: const Text('Retry'),
            ),
          ],
        ),
        data: (bands) {
          if (bands.isEmpty) {
            return Text(
              'This slab has no rate bands set.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            );
          }

          final issues = slabCoverageIssues(bands);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rates in this slab',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              for (final band in bands)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _rangeLabel(band, s),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Text(
                        s.formatAmount(band.ratePerUnit),
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

              // A slab is meant to price every unit from 1 upward. Anything
              // it misses becomes a billing decision nobody made, so say so
              // here rather than letting it surface as a wrong bill.
              if (issues.isNotEmpty) ...[
                const SizedBox(height: 10),
                Divider(
                  height: 1,
                  color: theme.colorScheme.outline.withValues(alpha: 0.15),
                ),
                const SizedBox(height: 10),
                for (final issue in issues)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 15,
                          color: theme.colorScheme.error,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            issue,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// "51 – 100 units", or "111+ units" for the open-ended top band.
  String _rangeLabel(WaterRateSlabBand band, AppStrings s) {
    final from = s.formatNumber(band.fromUnit);
    if (band.isOpenEnded) return '$from+ units';
    return '$from – ${s.formatNumber(band.toUnit!)} units';
  }
}

// ── Section header ────────────────────────────────────────────────────────────
// Icon badge + title/subtitle — matches the pattern used elsewhere in the app.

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
          ],
        ),
      ],
    );
  }
}

// ── Location picker field ──────────────────────────────────────────────────
// Matches the consumer/date picker style from the add-payment screen.

class _LocationPickerField extends StatelessWidget {
  const _LocationPickerField({
    required this.theme,
    required this.location,
    required this.hasError,
    required this.onTap,
  });

  final ThemeData theme;
  final LatLng? location;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPicked = location != null;

    return InkWell(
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
              child: Icon(
                Icons.location_on_rounded,
                size: 18,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: isPicked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Location selected',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Lat ${location!.latitude.toStringAsFixed(6)}, '
                          'Lng ${location!.longitude.toStringAsFixed(6)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.55,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Text(
                      'Tap to pick location on map',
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
    );
  }
}
