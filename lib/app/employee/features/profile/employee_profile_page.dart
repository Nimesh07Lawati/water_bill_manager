import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/providers/theme_mode_providers.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';

class EmployeeProfilePage extends ConsumerWidget {
  const EmployeeProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    // Pattern-matched the way profile_photo_provider.dart reads the session,
    // so there is one idiom for "the signed-in user's claims".
    final claims = switch (ref.watch(authNotifierProvider)) {
      AuthAuthenticated(:final session) => session.claims,
      _ => null,
    };
    final displayName = (claims?.name ?? '').trim();
    final employeeId = (claims?.userId ?? '').trim();
    final locale = ref.watch(localeProvider);
    final isNepali = locale.languageCode == 'ne';
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark
        ? true
        : themeMode == ThemeMode.light
        ? false
        : theme.brightness == Brightness.dark; // fallback for "system"

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ── Page title ───────────────────────────────────────────
            Text(
              'Profile',
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 20),

            /// ── Avatar + name row ─────────────────────────────────────
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  ),
                  child: Icon(
                    Icons.person_rounded,
                    color: theme.colorScheme.primary,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName.isEmpty ? '—' : displayName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.meterReader,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.55,
                        ),
                      ),
                    ),
                    // Hidden rather than shown blank when the JWT carries no
                    // subject — a labelled empty value reads as a bug.
                    if (employeeId.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Employee ID: $employeeId',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),

            const SizedBox(height: 28),

            /// ── Preferences group ──────────────────────────────────────
            _SettingsGroup(
              theme: theme,
              children: [
                _PreferenceRow(
                  theme: theme,
                  icon: Icons.language_rounded,
                  title: 'Language Preference',
                  valueLabel: isNepali ? 'नेपाली' : 'English',
                  trailing: _MiniToggle(
                    theme: theme,
                    value: isNepali,
                    leftLabel: 'EN',
                    rightLabel: 'NP',
                    onChanged: (_) {
                      ref.read(localeProvider.notifier).state = isNepali
                          ? const Locale('en')
                          : const Locale('ne');
                    },
                  ),
                ),
                _PreferenceRow(
                  theme: theme,
                  icon: isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  title: 'Theme Preference',
                  valueLabel: isDarkMode ? 'Dark' : 'Light',
                  trailing: _MiniToggle(
                    theme: theme,
                    value: isDarkMode,
                    leftIcon: Icons.light_mode_rounded,
                    rightIcon: Icons.dark_mode_rounded,
                    onChanged: (_) {
                      ref.read(themeModeProvider.notifier).toggle();
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            /// ── Account settings group ─────────────────────────────────
            _SettingsGroup(
              theme: theme,
              children: [
                _SettingRow(
                  theme: theme,
                  icon: Icons.person_outline_rounded,
                  title: 'Edit Profile',
                  subtitle: 'Update your personal information',
                ),
                _SettingRow(
                  theme: theme,
                  icon: Icons.security_rounded,
                  title: 'Change Password',
                  subtitle: 'Update your security credentials',
                ),
                _SettingRow(
                  theme: theme,
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Manage notification preferences',
                ),
                _SettingRow(
                  theme: theme,
                  icon: Icons.help_outline_rounded,
                  title: 'Help & Support',
                  subtitle: 'Get assistance or contact support',
                ),
              ],
            ),

            const SizedBox(height: 16),

            /// ── Logout group ─────────────────────────────────────────
            _SettingsGroup(
              theme: theme,
              children: [
                _SettingRow(
                  theme: theme,
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  subtitle: 'Sign out from your account',
                  isDestructive: true,
                  onTap: () => _handleLogout(context, ref),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppLogoutDialog.show(context);
    if (!confirmed) return;

    await ref.read(authNotifierProvider.notifier).logout();

    if (context.mounted) {
      context.go(AppRoutes.login);
    }
  }

  // AuthNotifier.logout() clears the stored JWT/refresh token and resets
  // the state, which is what drives the router's redirect back to /login.
  // --- Firebase logout, kept for reference / future Firebase restore ---
  // await ref.read(googleSignInProvider).signOut();
  // await ref.read(firebaseAuthProvider).signOut();
}

// ── Settings group ───────────────────────────────────────────────────────────
// One rounded card holding several rows, with a thin divider between each —
// matches the "Update to Premium / Restore Premium" grouped card style.

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.theme, required this.children});

  final ThemeData theme;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1)
              Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: theme.colorScheme.outline.withValues(alpha: 0.1),
              ),
          ],
        ],
      ),
    );
  }
}

// ── Setting row (navigational) ───────────────────────────────────────────────

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.theme,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isDestructive = false,
    this.onTap,
  });

  final ThemeData theme;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDestructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tint = isDestructive ? Colors.red : theme.colorScheme.primary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: tint, size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? Colors.red : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Preference row (icon + label + inline toggle) ────────────────────────────

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.theme,
    required this.icon,
    required this.title,
    required this.valueLabel,
    required this.trailing,
  });

  final ThemeData theme;
  final IconData icon;
  final String title;
  final String valueLabel;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  valueLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

// ── Mini toggle ───────────────────────────────────────────────────────────────
// Compact pill switch used for language and theme preference rows.

class _MiniToggle extends StatelessWidget {
  const _MiniToggle({
    required this.theme,
    required this.value,
    required this.onChanged,
    this.leftLabel,
    this.rightLabel,
    this.leftIcon,
    this.rightIcon,
  });

  final ThemeData theme;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? leftLabel;
  final String? rightLabel;
  final IconData? leftIcon;
  final IconData? rightIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leftLabel != null)
            Text(
              leftLabel!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: !value
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                fontWeight: !value ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          if (leftIcon != null)
            Icon(
              leftIcon,
              size: 16,
              color: !value
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
          Transform.scale(
            scale: 0.75,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: Colors.white,
              activeTrackColor: theme.colorScheme.primary.withValues(
                alpha: 0.5,
              ),
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: theme.colorScheme.outline.withValues(
                alpha: 0.3,
              ),
            ),
          ),
          if (rightLabel != null)
            Text(
              rightLabel!,
              style: theme.textTheme.labelSmall?.copyWith(
                color: value
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                fontWeight: value ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          if (rightIcon != null)
            Icon(
              rightIcon,
              size: 16,
              color: value
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.4),
            ),
        ],
      ),
    );
  }
}
