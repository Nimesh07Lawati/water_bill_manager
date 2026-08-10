import 'package:latlong2/latlong.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/add_house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/household/data/nepal_locations_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/household/data/water_tariff_plan_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart'; // update path to wherever you place household_repo.dart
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

  // ── Tariff plan + map-picked coordinates ─────────────────────────────────
  WaterTariffPlan? _selectedTariffPlan;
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

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Household "),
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
            /// ── Section: Personal Info ────────────────────────────────
            _SectionLabel(label: s.personalInformation),
            const SizedBox(height: 12),

            AppInput(
              label: s.fullName,
              hintText: 'e.g. Ramesh Dhakal',
              controller: _nameCtrl,
              errorText: _nameError,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: "Family Members",
              hintText: 'e.g. 5',
              controller: _familyMemberCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),

            AppInput(
              label: "Phone Number",
              hintText: 'e.g. 9800000000',
              controller: _contactCtrl,
              errorText: _contactError,
              keyboardType: TextInputType.phone,
              onChanged: (_) {
                if (_contactError != null) setState(() => _contactError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: "Email",
              hintText: 'e.g. ramesh@gmail.com',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 24),

            /// ── Section: Location ──────────────────────────────────────
            _SectionLabel(label: "Location Details"),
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
                  style: TextStyle(color: Colors.red.shade600),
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
                    DropdownButtonFormField<NepalProvince>(
                      initialValue: _selectedProvince,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Province',
                        errorText: _provinceError,
                        filled: true,
                        fillColor: theme.colorScheme.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: provinces
                          .map(
                            (p) =>
                                DropdownMenuItem(value: p, child: Text(p.name)),
                          )
                          .toList(),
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

                    DropdownButtonFormField<NepalDistrict>(
                      initialValue: _selectedDistrict,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'District',
                        errorText: _districtError,
                        filled: true,
                        fillColor: theme.colorScheme.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: districts
                          .map(
                            (d) =>
                                DropdownMenuItem(value: d, child: Text(d.name)),
                          )
                          .toList(),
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

                    DropdownButtonFormField<NepalMunicipality>(
                      initialValue: _selectedMunicipality,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Municipality',
                        errorText: _municipalityError,
                        filled: true,
                        fillColor: theme.colorScheme.surfaceContainerLow,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: municipalities
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(
                                '${m.name} (${m.type})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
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
              label: "Ward Number",
              hintText: 'e.g. 11',
              controller: _wardCtrl,
              errorText: _wardError,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                if (_wardError != null) setState(() => _wardError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: "Tole",
              hintText: 'e.g. Adarshatole',
              controller: _toleCtrl,
              errorText: _toleError,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_toleError != null) setState(() => _toleError = null);
              },
            ),
            const SizedBox(height: 14),

            // ── Map-picked coordinates ────────────────────────────────
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: _pickLocation,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _locationError != null
                        ? Colors.red.shade400
                        : theme.colorScheme.outline.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _pickedLocation == null
                            ? 'Tap to pick location on map'
                            : 'Lat: ${_pickedLocation!.latitude.toStringAsFixed(6)}, '
                                  'Lng: ${_pickedLocation!.longitude.toStringAsFixed(6)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ),
            if (_locationError != null)
              Padding(
                padding: const EdgeInsets.only(top: 4, left: 4),
                child: Text(
                  _locationError!,
                  style: TextStyle(color: Colors.red.shade600, fontSize: 12),
                ),
              ),

            const SizedBox(height: 24),

            /// ── Section: Billing ──────────────────────────────────────
            _SectionLabel(label: "Billing Details"),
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
                  style: TextStyle(color: Colors.red.shade600),
                ),
              ),
              data: (plans) => DropdownButtonFormField<WaterTariffPlan>(
                initialValue: _selectedTariffPlan,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Water Tariff Plan',
                  errorText: _tariffPlanError,
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: plans
                    .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                    .toList(),
                onChanged: (value) => setState(() {
                  _selectedTariffPlan = value;
                  _tariffPlanError = null;
                }),
              ),
            ),

            const SizedBox(height: 24),

            /// ── Section: Registration ─────────────────────────────────
            _SectionLabel(label: "Registration Details"),
            const SizedBox(height: 12),

            AppInput(
              label: "Registration Date",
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
              label: "Save Household",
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
