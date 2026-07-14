import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/app_core/services/snackbar_services.dart';
import 'package:water_bill_manager/app/employee/data/model/add_house_hold_model.dart';
import 'package:water_bill_manager/app/employee/data/repo/household_repo.dart'; // update path to wherever you place household_repo.dart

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
  final _provinceCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _municipalityCtrl = TextEditingController();
  final _vdcCtrl = TextEditingController(text: '0');
  final _wardCtrl = TextEditingController();
  final _toleCtrl = TextEditingController();
  final _registrationDateCtrl = TextEditingController();

  String? _nameError;
  String? _contactError;
  String? _wardError;
  String? _toleError;
  String? _registrationDateError;

  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _familyMemberCtrl.dispose();
    _contactCtrl.dispose();
    _emailCtrl.dispose();
    _provinceCtrl.dispose();
    _districtCtrl.dispose();
    _municipalityCtrl.dispose();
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
      _wardError = _wardCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : int.tryParse(_wardCtrl.text.trim()) == null
          ? s.enterValidNumber
          : null;
      _toleError = _toleCtrl.text.trim().isEmpty ? s.fieldRequired : null;
      _registrationDateError = _registrationDateCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : null;
    });
    return [
      _nameError,
      _contactError,
      _wardError,
      _toleError,
      _registrationDateError,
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
      provinceId: int.tryParse(_provinceCtrl.text.trim()) ?? 0,
      districtId: int.tryParse(_districtCtrl.text.trim()) ?? 0,
      municipalityId: int.tryParse(_municipalityCtrl.text.trim()) ?? 0,
      vdcId: int.tryParse(_vdcCtrl.text.trim()) ?? 0,
      wardNumber: int.tryParse(_wardCtrl.text.trim()) ?? 0,
      tole: _toleCtrl.text.trim(),
      registrationDate: _registrationDateCtrl.text.trim(),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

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
                      Icons.home_rounded,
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
                          "Add Household",
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Fill in the details below to add a new household.",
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

            AppInput(
              label: "Province",
              hintText: 'e.g. 1',
              controller: _provinceCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),

            AppInput(
              label: "District",
              hintText: 'e.g. 1',
              controller: _districtCtrl,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 14),

            AppInput(
              label: "Municipality",
              hintText: 'e.g. 1',
              controller: _municipalityCtrl,
              keyboardType: TextInputType.number,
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
