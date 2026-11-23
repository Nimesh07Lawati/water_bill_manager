// lib/app/comitee/features/admin_profile/screens/admin_edit_profile_page.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/features/profile_photo/profile_avatar.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/app_core/widgets/feature_pending_notice.dart';
import 'package:water_bill_manager/app/app_core/widgets/form_app_bar.dart';

/// Edit the signed-in admin's own details.
///
/// The fields are prefilled from the session JWT, which is the only place
/// these values live today — there is no profile endpoint to read from, and
/// none to write back to, so [_save] refuses rather than pretending.
///
/// The photo is the exception and genuinely works: it is stored on the device
/// by the profile-photo provider, not on the server.
class AdminEditProfilePage extends ConsumerStatefulWidget {
  const AdminEditProfilePage({super.key});

  @override
  ConsumerState<AdminEditProfilePage> createState() =>
      _AdminEditProfilePageState();
}

class _AdminEditProfilePageState extends ConsumerState<AdminEditProfilePage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  final _phoneCtrl = TextEditingController();

  String? _nameError;

  @override
  void initState() {
    super.initState();
    final claims = switch (ref.read(authNotifierProvider)) {
      AuthAuthenticated(:final session) => session.claims,
      _ => null,
    };
    _nameCtrl = TextEditingController(text: claims?.name ?? '');
    _emailCtrl = TextEditingController(text: claims?.email ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _save() {
    // Validation still runs, so the form is exercisable and the rules are
    // already in place for whenever the endpoint lands.
    setState(() {
      _nameError = _nameCtrl.text.trim().isEmpty
          ? ref.read(stringsProvider).fieldRequired
          : null;
    });
    if (_nameError != null) return;

    SnackbarService.showTop(
      context,
      'Profile changes cannot be saved yet.',
      icon: Icons.cloud_off_rounded,
      backgroundColor: const Color(0xFFDD7B14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: FormAppBar(s.editProfile),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FeaturePendingNotice(
              message:
                  'There is no profile endpoint on the API yet, so name, '
                  'email and phone cannot be saved. The photo below is stored '
                  'on this device and does work.',
            ),
            const SizedBox(height: 20),

            const Center(child: ProfileAvatar(size: 88)),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'Tap the photo to change it',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 24),

            AppInput(
              label: s.fullName,
              hintText: 'Enter full name',
              controller: _nameCtrl,
              errorText: _nameError,
              textCapitalization: TextCapitalization.words,
              prefixIcon: const Icon(Icons.person_outline_rounded),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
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
            const SizedBox(height: 14),

            AppInput(
              label: s.phoneNumber,
              hintText: 'Enter phone number',
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(Icons.call_outlined),
            ),
            const SizedBox(height: 32),

            AppButton(label: 'Save changes', onPressed: _save),
          ],
        ),
      ),
    );
  }
}
