import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/comitee/features/consumer/consumer_model.dart';

// this is static maybe i need this in future and all of its model and list page
class AdminAddConsumerPage extends ConsumerStatefulWidget {
  const AdminAddConsumerPage({super.key});

  @override
  ConsumerState<AdminAddConsumerPage> createState() =>
      _AddConsumerScreenState();
}

class _AddConsumerScreenState extends ConsumerState<AdminAddConsumerPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _idCtrl = TextEditingController();
  final _meterCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _lastReadingCtrl = TextEditingController(text: '0');

  // Track error strings manually since AppInput uses errorText, not validator
  String? _nameError;
  String? _idError;
  String? _meterError;
  String? _addressError;
  String? _readingError;

  bool _isActive = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _idCtrl.dispose();
    _meterCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _lastReadingCtrl.dispose();
    super.dispose();
  }

  bool _validate(AppStrings s) {
    setState(() {
      _nameError = _nameCtrl.text.trim().isEmpty ? s.fieldRequired : null;
      _idError = _idCtrl.text.trim().isEmpty ? s.fieldRequired : null;
      _meterError = _meterCtrl.text.trim().isEmpty ? s.fieldRequired : null;
      _addressError = _addressCtrl.text.trim().isEmpty ? s.fieldRequired : null;
      _readingError = _lastReadingCtrl.text.trim().isEmpty
          ? s.fieldRequired
          : double.tryParse(_lastReadingCtrl.text.trim()) == null
          ? s.enterValidNumber
          : null;
    });
    return [
      _nameError,
      _idError,
      _meterError,
      _addressError,
      _readingError,
    ].every((e) => e == null);
  }

  Future<void> _submit(AppStrings s) async {
    if (!_validate(s)) return;

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 700));

    final newConsumer = ConsumerModel(
      id: _idCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      meterNumber: _meterCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      lastReading: _lastReadingCtrl.text.trim(),
      outstandingDue: 0,
      isActive: _isActive,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      context.pop(newConsumer);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    // Accounts for device nav bar height so the button is never hidden
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          s.addConsumer,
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
                      Icons.person_add_rounded,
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
                          s.addConsumer,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          s.fillInConsumerDetails,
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
              hintText: 'e.g. Ram Bahadur Thapa',
              controller: _nameCtrl,
              errorText: _nameError,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: s.phoneNumber,
              hintText: 'e.g. 9800000000',
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
            ),

            const SizedBox(height: 24),

            /// ── Section: Consumer Details ─────────────────────────────
            _SectionLabel(label: s.consumerDetails),
            const SizedBox(height: 12),

            AppInput(
              label: s.consumerId,
              hintText: 'e.g. WB-001',
              controller: _idCtrl,
              errorText: _idError,
              onChanged: (_) {
                if (_idError != null) setState(() => _idError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: s.meterNumber,
              hintText: 'e.g. MTR-2024-001',
              controller: _meterCtrl,
              errorText: _meterError,
              onChanged: (_) {
                if (_meterError != null) setState(() => _meterError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: s.address,
              hintText: 'e.g. Ward-3, Damak',
              controller: _addressCtrl,
              errorText: _addressError,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_addressError != null) setState(() => _addressError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: s.initialMeterReading,
              hintText: 'e.g. 0',
              controller: _lastReadingCtrl,
              errorText: _readingError,
              keyboardType: TextInputType.number,
              onChanged: (_) {
                if (_readingError != null) setState(() => _readingError = null);
              },
            ),

            const SizedBox(height: 24),

            /// ── Section: Status ───────────────────────────────────────
            _SectionLabel(label: s.accountStatus),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.12),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          (_isActive
                                  ? AppColors.success
                                  : theme.colorScheme.outline)
                              .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _isActive
                          ? Icons.check_circle_outline_rounded
                          : Icons.cancel_outlined,
                      color: _isActive
                          ? AppColors.success
                          : theme.colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.connectionStatus,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _isActive ? s.active : s.inactive,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: _isActive
                                ? AppColors.success
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    value: _isActive,
                    onChanged: (v) => setState(() => _isActive = v),
                    activeThumbColor: AppColors.success,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 36),

            /// ── Submit Button ─────────────────────────────────────────
            AppButton(
              label: s.saveConsumer,
              isLoading: _isLoading,
              onPressed: () => _submit(s),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section Label ─────────────────────────────────────────────────────────────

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
