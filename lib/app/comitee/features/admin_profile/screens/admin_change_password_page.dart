// lib/app/comitee/features/admin_profile/screens/admin_change_password_page.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/utility/app_validators.dart';
import 'package:water_bill_manager/app/app_core/widgets/feature_pending_notice.dart';
import 'package:water_bill_manager/app/app_core/widgets/form_app_bar.dart';

/// Change the signed-in admin's password.
///
/// Every rule below runs for real — the checks are the part that does not
/// need a server, and having them in place now means the endpoint can be
/// dropped in without revisiting the form.
///
/// What it will not do is claim success. There is no change-password endpoint
/// yet, and a form that said "password updated" without updating anything
/// would leave the admin locked out of an account they thought they had
/// secured.
class AdminChangePasswordPage extends ConsumerStatefulWidget {
  const AdminChangePasswordPage({super.key});

  @override
  ConsumerState<AdminChangePasswordPage> createState() =>
      _AdminChangePasswordPageState();
}

class _AdminChangePasswordPageState
    extends ConsumerState<AdminChangePasswordPage> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  String? _currentError;
  String? _newError;
  String? _confirmError;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  bool _validate() {
    final current = _currentCtrl.text;
    final next = _newCtrl.text;
    final confirm = _confirmCtrl.text;

    setState(() {
      _currentError = current.isEmpty ? 'Enter your current password' : null;
      _newError = AppValidators.validatePassword(next);
      // Only flagged once the new password itself is acceptable, so the user
      // is not chasing two errors for one mistake.
      _confirmError = _newError != null
          ? null
          : confirm.isEmpty
          ? 'Re-enter the new password'
          : confirm != next
          ? 'The passwords do not match'
          : next == current
          ? 'The new password must differ from the current one'
          : null;
    });

    return _currentError == null && _newError == null && _confirmError == null;
  }

  void _save() {
    if (!_validate()) return;

    SnackbarService.showTop(
      context,
      'Password changes cannot be saved yet.',
      icon: Icons.cloud_off_rounded,
      backgroundColor: const Color(0xFFDD7B14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    Widget eye(bool obscured, VoidCallback onTap) => IconButton(
      icon: Icon(
        obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 20,
        color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
      ),
      onPressed: onTap,
    );

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: FormAppBar(s.changePassword),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FeaturePendingNotice(
              message:
                  'The API has no change-password endpoint yet. The rules '
                  'below are checked, but nothing is sent — your password is '
                  'unchanged.',
            ),
            const SizedBox(height: 20),

            AppInput(
              label: 'Current password',
              hintText: 'Enter current password',
              controller: _currentCtrl,
              obscureText: _obscureCurrent,
              errorText: _currentError,
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: eye(
                _obscureCurrent,
                () => setState(() => _obscureCurrent = !_obscureCurrent),
              ),
              onChanged: (_) {
                if (_currentError != null) {
                  setState(() => _currentError = null);
                }
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'New password',
              hintText: 'Enter new password',
              controller: _newCtrl,
              obscureText: _obscureNew,
              errorText: _newError,
              prefixIcon: const Icon(Icons.key_outlined),
              suffixIcon: eye(
                _obscureNew,
                () => setState(() => _obscureNew = !_obscureNew),
              ),
              onChanged: (_) {
                if (_newError != null) setState(() => _newError = null);
              },
            ),
            const SizedBox(height: 14),

            AppInput(
              label: 'Confirm new password',
              hintText: 'Re-enter new password',
              controller: _confirmCtrl,
              obscureText: _obscureConfirm,
              errorText: _confirmError,
              prefixIcon: const Icon(Icons.key_outlined),
              suffixIcon: eye(
                _obscureConfirm,
                () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
              onChanged: (_) {
                if (_confirmError != null) {
                  setState(() => _confirmError = null);
                }
              },
            ),
            const SizedBox(height: 32),

            AppButton(label: s.changePassword, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
