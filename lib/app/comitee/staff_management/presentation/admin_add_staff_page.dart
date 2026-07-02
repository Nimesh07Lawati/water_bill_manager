import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/app_core/services/snackbar_services.dart';
import 'package:water_bill_manager/app/comitee/staff_management/data/data_source/staff_repo.dart';
import 'package:water_bill_manager/app/comitee/staff_management/data/model/add_staff_request.dart'; // update path

enum _Gender { male, female, other }

extension on _Gender {
  int get value => switch (this) {
    _Gender.male => 1,
    _Gender.female => 2,
    _Gender.other => 3,
  };

  String get label => switch (this) {
    _Gender.male => 'Male',
    _Gender.female => 'Female',
    _Gender.other => 'Other',
  };
}

class AddStaffScreen extends ConsumerStatefulWidget {
  const AddStaffScreen({super.key});

  @override
  ConsumerState<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends ConsumerState<AddStaffScreen> {
  final _formKey = GlobalKey<FormState>();

  final _employeeCodeController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _nidController = TextEditingController();
  final _addressController = TextEditingController();

  _Gender _selectedGender = _Gender.male;
  NepaliDateTime? _dob;
  NepaliDateTime? _joiningDate;

  bool _isSubmitting = false;

  String? _employeeCodeError;
  String? _fullNameError;
  String? _contactError;
  String? _emailError;
  String? _nidError;
  String? _addressError;
  String? _dobError;
  String? _joiningDateError;

  @override
  void dispose() {
    _employeeCodeController.dispose();
    _fullNameController.dispose();
    _contactController.dispose();
    _emailController.dispose();
    _nidController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String _formatBs(NepaliDateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate({required bool isDob}) async {
    final now = NepaliDateTime.now();
    final picked = await showNepaliDatePicker(
      context: context,
      initialDate: (isDob ? _dob : _joiningDate) ?? now,
      firstDate: NepaliDateTime(1970, 1, 1),
      lastDate: now,
      initialDatePickerMode: DatePickerMode.day,
    );
    if (picked != null) {
      setState(() {
        if (isDob) {
          _dob = picked;
          _dobError = null;
        } else {
          _joiningDate = picked;
          _joiningDateError = null;
        }
      });
    }
  }

  bool _validate() {
    setState(() {
      _employeeCodeError = _employeeCodeController.text.trim().isEmpty
          ? 'Employee code is required'
          : null;
      _fullNameError = _fullNameController.text.trim().isEmpty
          ? 'Full name is required'
          : null;
      _contactError = _contactController.text.trim().isEmpty
          ? 'Contact number is required'
          : null;
      _emailError = _emailController.text.trim().isEmpty
          ? 'Email is required'
          : !_emailController.text.contains('@')
          ? 'Enter a valid email'
          : null;
      _nidError = _nidController.text.trim().isEmpty ? 'NID is required' : null;
      _addressError = _addressController.text.trim().isEmpty
          ? 'Address is required'
          : null;
      _dobError = _dob == null ? 'Date of birth is required' : null;
      _joiningDateError = _joiningDate == null
          ? 'Joining date is required'
          : null;
    });

    return _employeeCodeError == null &&
        _fullNameError == null &&
        _contactError == null &&
        _emailError == null &&
        _nidError == null &&
        _addressError == null &&
        _dobError == null &&
        _joiningDateError == null;
  }

  Future<void> _submit() async {
    if (!_validate()) return;

    setState(() => _isSubmitting = true);

    final request = AddStaffRequest(
      employeeCode: _employeeCodeController.text.trim(),
      fullName: _fullNameController.text.trim(),
      gender: _selectedGender.value,
      dob: _formatBs(_dob!),
      contactNumber: _contactController.text.trim(),
      email: _emailController.text.trim(),
      nid: _nidController.text.trim(),
      address: _addressController.text.trim(),
      joiningDate: _formatBs(_joiningDate!),
    );

    final result = await ref.read(staffRepositoryProvider).addStaff(request);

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
      (staff) {
        SnackbarService.showTop(
          context,
          '${staff.fullName} added successfully',
          icon: Icons.check_circle_outline_rounded,
          backgroundColor: Colors.green.shade600,
        );
        context.pop(
          true,
        ); // pop with a result the list screen can use to refresh
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Staff'), elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppInput(
                  label: 'Employee Code',
                  hintText: 'e.g. ME2083',
                  controller: _employeeCodeController,
                  errorText: _employeeCodeError,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: 16),

                AppInput(
                  label: 'Full Name',
                  hintText: 'e.g. Ram Bahadur',
                  controller: _fullNameController,
                  errorText: _fullNameError,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 16),

                /// ── Gender Selector ─────────────────────────────────────
                Text(
                  'Gender',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: _Gender.values.map((g) {
                    final isSelected = _selectedGender == g;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: g != _Gender.values.last ? 8 : 0,
                        ),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedGender = g),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? theme.colorScheme.primary.withValues(
                                      alpha: 0.1,
                                    )
                                  : theme.colorScheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.outline.withValues(
                                        alpha: 0.4,
                                      ),
                              ),
                            ),
                            child: Text(
                              g.label,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.onSurface,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                /// ── Date of Birth (BS) ──────────────────────────────────
                AppInput(
                  label: 'Date of Birth (B.S.)',
                  hintText: 'YYYY-MM-DD',
                  readOnly: true,
                  onTap: () => _pickDate(isDob: true),
                  controller: TextEditingController(
                    text: _dob != null ? _formatBs(_dob!) : '',
                  ),
                  errorText: _dobError,
                  suffixIcon: const Icon(Icons.calendar_month_rounded),
                ),
                const SizedBox(height: 16),

                /// ── Joining Date (BS) ───────────────────────────────────
                AppInput(
                  label: 'Joining Date (B.S.)',
                  hintText: 'YYYY-MM-DD',
                  readOnly: true,
                  onTap: () => _pickDate(isDob: false),
                  controller: TextEditingController(
                    text: _joiningDate != null ? _formatBs(_joiningDate!) : '',
                  ),
                  errorText: _joiningDateError,
                  suffixIcon: const Icon(Icons.calendar_month_rounded),
                ),
                const SizedBox(height: 16),

                AppInput(
                  label: 'Contact Number',
                  hintText: 'e.g. 9800000000',
                  controller: _contactController,
                  errorText: _contactError,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),

                AppInput(
                  label: 'Email',
                  hintText: 'e.g. name@example.com',
                  controller: _emailController,
                  errorText: _emailError,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),

                AppInput(
                  label: 'National ID (NID)',
                  hintText: 'Citizenship / NID number',
                  controller: _nidController,
                  errorText: _nidError,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),

                AppInput(
                  label: 'Address',
                  hintText: 'e.g. Biratnagar-5, Morang',
                  controller: _addressController,
                  errorText: _addressError,
                  textInputAction: TextInputAction.done,
                  maxLines: 2,
                ),
                const SizedBox(height: 32),

                AppButton(
                  label: 'Add Staff',
                  isLoading: _isSubmitting,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
