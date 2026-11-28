import 'package:water_bill_manager/app/app_core/widgets/app_dropdown.dart';
import 'package:water_bill_manager/app/app_core/widgets/form_app_bar.dart';
import 'package:latlong2/latlong.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/add_house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/update_house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_repo.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart'; // update path to wherever you place household_repo.dart
import 'package:water_bill_manager/app/employee/features/household/data/nepal_locations_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_rate_slab_band_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_rate_slab_model.dart';
import 'package:water_bill_manager/app/employee/features/household/data/water_tariff_plan_model.dart';
import 'package:water_bill_manager/app/employee/features/household/pick_location_page.dart'; // update path to wherever you place it

class AddHouseholdPage extends ConsumerStatefulWidget {
  const AddHouseholdPage({super.key, this.household});

  /// The household being edited, or null to register a new one. The same
  /// form serves both: the fields, validation and rate-slab ladder are
  /// identical, and only the verb at submit differs.
  final HouseholdItem? household;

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

  /// One key per validated field. Declared — and consulted — in the order
  /// the fields appear down the form, which is not the order [_validate]
  /// happens to set the messages in: the error worth scrolling to is the
  /// first one a reader would meet going down, not the first one assigned.
  final _nameKey = GlobalKey();
  final _contactKey = GlobalKey();
  final _provinceKey = GlobalKey();
  final _districtKey = GlobalKey();
  final _municipalityKey = GlobalKey();
  final _wardKey = GlobalKey();
  final _toleKey = GlobalKey();
  final _locationKey = GlobalKey();
  final _tariffPlanKey = GlobalKey();
  final _rateSlabKey = GlobalKey();
  final _registrationDateKey = GlobalKey();

  bool get _isEditing => widget.household != null;

  @override
  void initState() {
    super.initState();
    final household = widget.household;
    if (household == null) return;

    _nameCtrl.text = household.consumerName;
    _familyMemberCtrl.text = household.familyMember.toString();
    _contactCtrl.text = household.contactNumber;
    _emailCtrl.text = household.email;
    _vdcCtrl.text = household.vdcId.toString();
    _wardCtrl.text = household.wardNumber.toString();
    _toleCtrl.text = household.tole;
    _registrationDateCtrl.text = household.registrationDate;

    // (0, 0) is what the API returns for a household registered without a
    // map pin, not a real place off the coast of Africa — leave the picker
    // empty so the reader sets it rather than saving a bogus coordinate.
    if (household.latitude != 0 || household.longitude != 0) {
      _pickedLocation = LatLng(household.latitude, household.longitude);
    }

    _restoreLocationSelects(household);
    _restoreRateSlab(household.id);
  }

  /// Turns the stored province/district/municipality ids back into the
  /// objects the dropdowns hold, once the location data has loaded.
  Future<void> _restoreLocationSelects(HouseholdItem household) async {
    final List<NepalProvince> provinces;
    try {
      provinces = await ref.read(nepalProvincesProvider.future);
    } catch (_) {
      return; // The dropdowns render their own load error.
    }
    if (!mounted) return;

    NepalProvince? province;
    for (final p in provinces) {
      if (p.id == household.provinceId) {
        province = p;
        break;
      }
    }
    if (province == null) return;

    NepalDistrict? district;
    for (final d in province.districts) {
      if (d.id == household.districtId) {
        district = d;
        break;
      }
    }

    NepalMunicipality? municipality;
    for (final m in district?.municipalities ?? const <NepalMunicipality>[]) {
      if (m.id == household.municipalityId) {
        municipality = m;
        break;
      }
    }

    setState(() {
      _selectedProvince = province;
      _selectedDistrict = district;
      _selectedMunicipality = municipality;
    });
  }

  /// The household list does not report which rate slab a household is on;
  /// the transaction-details endpoint is the only thing that does. Any
  /// failure here just leaves the dropdown empty for the reader to set.
  Future<void> _restoreRateSlab(String householdId) async {
    try {
      final details = await ref.read(
        transactionDetailsByHouseholdProvider(householdId).future,
      );
      final slabs = await ref.read(waterRateSlabsProvider.future);
      if (!mounted) return;

      for (final slab in slabs) {
        if (slab.id == details.waterRateSlabId) {
          setState(() => _selectedRateSlab = slab);
          return;
        }
      }
    } catch (_) {
      // No prior transaction, or the lookup failed — nothing to restore.
    }
  }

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

  /// Brings the first field that failed validation into view.
  ///
  /// The form runs several screens tall, so a submit from the bottom would
  /// otherwise look like nothing happened at all — the message it was
  /// rejected on sits far above the button that was just pressed.
  void _scrollToFirstError() {
    for (final (error, key) in <(String?, GlobalKey)>[
      (_nameError, _nameKey),
      (_contactError, _contactKey),
      (_provinceError, _provinceKey),
      (_districtError, _districtKey),
      (_municipalityError, _municipalityKey),
      (_wardError, _wardKey),
      (_toleError, _toleKey),
      (_locationError, _locationKey),
      (_tariffPlanError, _tariffPlanKey),
      (_rateSlabError, _rateSlabKey),
      (_registrationDateError, _registrationDateKey),
    ]) {
      if (error == null) continue;

      // A dropdown still loading its options is not on screen to scroll to;
      // skip to the next error rather than giving up on the whole scroll.
      final fieldContext = key.currentContext;
      if (fieldContext == null) continue;

      Scrollable.ensureVisible(
        fieldContext,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        // A tenth of a viewport above the field, so it lands clear of the
        // app bar with its label visible rather than flush against the top.
        alignment: 0.1,
      );
      return;
    }
  }

  Future<void> _submit(AppStrings s) async {
    if (!_validate(s)) {
      // After the frame that _validate's setState scheduled: the error text
      // has to be laid out before the field's box includes it, or the scroll
      // stops just short of the message it is meant to reveal.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollToFirstError(),
      );
      return;
    }

    setState(() => _isLoading = true);

    if (_isEditing) {
      await _submitUpdate();
      return;
    }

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

  /// Saves an edit. Pops `true` so the consumer list knows to refetch —
  /// it is holding the pre-edit copy of this household.
  Future<void> _submitUpdate() async {
    final household = widget.household!;

    final request = UpdateHouseholdRequest(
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
        .updateHousehold(household.id, request);

    if (!mounted) return;
    setState(() => _isLoading = false);

    result.fold(
      (failure) => SnackbarService.showTop(
        context,
        failure.message,
        icon: Icons.error_outline_rounded,
        backgroundColor: Colors.red.shade600,
      ),
      (_) {
        SnackbarService.showTop(
          context,
          '${request.consumerName} updated',
          icon: Icons.check_circle_outline_rounded,
          backgroundColor: Colors.green.shade600,
        );
        context.pop(true);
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
      appBar: FormAppBar(_isEditing ? 'Edit Household' : 'Add Household'),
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
              key: _nameKey,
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
              key: _contactKey,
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
                      key: _provinceKey,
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
                      key: _districtKey,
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
                      key: _municipalityKey,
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
              key: _wardKey,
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
              key: _toleKey,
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
              key: _locationKey,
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
                key: _tariffPlanKey,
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

            // The household endpoints never report which tariff plan a
            // household is on — not the list, not the transaction details —
            // so an edit cannot restore it. The update body replaces every
            // field, so leaving it unset would wipe the plan server-side.
            // Saying so is the honest option until the API exposes it.
            if (_isEditing && _selectedTariffPlan == null) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 15,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'The current tariff plan is not reported by the API — '
                      'please confirm it before saving.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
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
                key: _rateSlabKey,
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
              key: _registrationDateKey,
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
              label: _isEditing ? 'Save Changes' : 'Save Household',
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
    super.key,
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
