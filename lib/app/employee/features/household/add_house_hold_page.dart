import 'package:latlong2/latlong.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/add_house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart'; // update path to wherever you place household_repo.dart
import 'package:water_bill_manager/app/employee/features/household/data/nepal_locations_model.dart';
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
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Add Household',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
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
              hintText: 'Enter full name',
              controller: _nameCtrl,
              errorText: _nameError,
              textCapitalization: TextCapitalization.words,
              prefixIcon: const Icon(Icons.badge_outlined),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'Family Members',
              hintText: 'Enter family count',
              controller: _familyMemberCtrl,
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Icons.groups_outlined),
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'Phone Number',
              hintText: 'Enter phone number',
              controller: _contactCtrl,
              errorText: _contactError,
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(Icons.call_outlined),
              onChanged: (_) {
                if (_contactError != null) setState(() => _contactError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'Email',
              hintText: 'Enter email address',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.mail_outline_rounded),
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
                    _StyledDropdown<NepalProvince>(
                      theme: theme,
                      label: 'Province',
                      errorText: _provinceError,
                      value: _selectedProvince,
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

                    _StyledDropdown<NepalDistrict>(
                      theme: theme,
                      label: 'District',
                      errorText: _districtError,
                      value: _selectedDistrict,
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

                    _StyledDropdown<NepalMunicipality>(
                      theme: theme,
                      label: 'Municipality',
                      errorText: _municipalityError,
                      value: _selectedMunicipality,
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
              label: 'Ward Number',
              hintText: 'Enter ward number',
              controller: _wardCtrl,
              errorText: _wardError,
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Icons.pin_drop_outlined),
              onChanged: (_) {
                if (_wardError != null) setState(() => _wardError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'Tole',
              hintText: 'Enter tole name',
              controller: _toleCtrl,
              errorText: _toleError,
              textCapitalization: TextCapitalization.words,
              prefixIcon: const Icon(Icons.signpost_outlined),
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
              subtitle: 'Assign a water tariff plan',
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
              data: (plans) => _StyledDropdown<WaterTariffPlan>(
                theme: theme,
                label: 'Water Tariff Plan',
                errorText: _tariffPlanError,
                value: _selectedTariffPlan,
                items: plans
                    .map((p) => DropdownMenuItem(value: p, child: Text(p.name)))
                    .toList(),
                onChanged: (value) => setState(() {
                  _selectedTariffPlan = value;
                  _tariffPlanError = null;
                }),
              ),
            ),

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
              hintText: 'Enter registration date',
              controller: _registrationDateCtrl,
              errorText: _registrationDateError,
              keyboardType: TextInputType.number,
              prefixIcon: const Icon(Icons.calendar_today_rounded),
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

// ── Styled dropdown ───────────────────────────────────────────────────────────
// Wraps DropdownButtonFormField with the same border/radius language as
// AppInput and the other picker fields on this screen — visible outline
// instead of a borderless filled box.

class _StyledDropdown<T> extends StatelessWidget {
  const _StyledDropdown({
    required this.theme,
    required this.label,
    required this.items,
    required this.onChanged,
    this.value,
    this.errorText,
  });

  final ThemeData theme;
  final String label;
  final T? value;
  final String? errorText;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null && errorText!.isNotEmpty;
    final fieldColor = hasError
        ? theme.colorScheme.error
        : theme.colorScheme.outline;

    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w500,
          color: fieldColor,
        ),
        errorText: errorText,
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.4),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: hasError
                ? theme.colorScheme.error
                : theme.colorScheme.outline.withValues(alpha: 0.4),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: hasError
                ? theme.colorScheme.error
                : theme.colorScheme.primary,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: theme.colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: theme.colorScheme.error, width: 1.5),
        ),
      ),
      items: items,
      onChanged: onChanged,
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
