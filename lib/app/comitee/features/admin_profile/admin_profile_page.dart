import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/providers/theme_mode_providers.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';

class AdminProfilePage extends ConsumerWidget {
  const AdminProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final locale = ref.watch(localeProvider);
    final isNepali = locale.languageCode == 'ne';

    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark
        ? true
        : themeMode == ThemeMode.light
        ? false
        : theme.brightness == Brightness.dark; // fallback for "system"

    return Scaffold(
      appBar: AppBar(
        title: Text(s.adminProfile),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            /// ── Profile Header ─────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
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
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5),
                        width: 3,
                      ),
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Jalayan Kanya WUSC',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.administrator,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// ── Language Toggle Section ───────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.12),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.language_rounded,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.languagePreference,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          isNepali ? 'नेपाली' : 'English',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'EN',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: !isNepali
                                ? theme.colorScheme.primary
                                : Colors.grey,
                            fontWeight: !isNepali
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        Transform.scale(
                          scale: 0.75,
                          child: Switch(
                            value: isNepali,
                            onChanged: (_) {
                              ref.read(localeProvider.notifier).state = isNepali
                                  ? const Locale('en')
                                  : const Locale('ne');
                            },
                            activeThumbColor: Colors.white,
                            activeTrackColor: theme.colorScheme.primary
                                .withValues(alpha: 0.5),
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: Colors.grey.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        ),
                        Text(
                          'NP',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isNepali
                                ? theme.colorScheme.primary
                                : Colors.grey,
                            fontWeight: isNepali
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// ── Theme Toggle Section ──────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.12),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isDarkMode
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: theme.colorScheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Theme Preference',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          isDarkMode ? 'Dark' : 'Light',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.light_mode_rounded,
                          size: 16,
                          color: !isDarkMode
                              ? theme.colorScheme.primary
                              : Colors.grey,
                        ),
                        Transform.scale(
                          scale: 0.75,
                          child: Switch(
                            value: isDarkMode,
                            onChanged: (_) {
                              ref.read(themeModeProvider.notifier).toggle();
                            },
                            activeThumbColor: Colors.white,
                            activeTrackColor: theme.colorScheme.primary
                                .withValues(alpha: 0.5),
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: Colors.grey.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.dark_mode_rounded,
                          size: 16,
                          color: isDarkMode
                              ? theme.colorScheme.primary
                              : Colors.grey,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// ── Admin Settings ─────────────────────────────────────────
            _AdminSettingTile(
              icon: Icons.person_outline_rounded,
              title: s.editProfile,
              subtitle: s.updatePersonalInfo,
              onTap: () {
                // TODO: Navigate to edit admin profile
              },
            ),
            _AdminSettingTile(
              icon: Icons.security_rounded,
              title: s.changePassword,
              subtitle: s.updateSecurityCredentials,
              onTap: () {
                // TODO: Navigate to change password
              },
            ),
            _AdminSettingTile(
              icon: Icons.business_center_rounded,
              title: s.manageEmployees,
              subtitle: s.viewAndManageEmployees,
              onTap: () {
                context.push(AppRoutes.adminStaffList);
              },
            ),

            _AdminSettingTile(
              icon: Icons.notifications_outlined,
              title: s.notifications,
              subtitle: s.manageNotificationPreferences,
              onTap: () {
                // TODO: Navigate to notification settings
              },
            ),
            _AdminSettingTile(
              icon: Icons.help_outline_rounded,
              title: s.helpAndSupport,
              subtitle: s.getAssistanceOrContactSupport,
              onTap: () {
                // TODO: Navigate to help & support
              },
            ),
            _AdminSettingTile(
              icon: Icons.logout_rounded,
              title: s.logout,
              subtitle: s.signOutFromYourAccount,
              isDestructive: true,
              onTap: () async {
                _handleLogout(context, ref);
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _AdminSettingTile extends StatelessWidget {
  const _AdminSettingTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.08),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDestructive
                        ? Colors.red.withValues(alpha: 0.1)
                        : theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: isDestructive
                        ? Colors.red
                        : theme.colorScheme.primary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: isDestructive ? Colors.red : null,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.outline,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
  final confirmed = await AppLogoutDialog.show(context);
  if (!confirmed) return;

  await ref.read(authNotifierProvider.notifier).logout();

  if (context.mounted) {
    context.go(AppRoutes.login);
  }
}

// --- OLD JWT-based logout, kept for reference / future API restore ---
// await ref.read(authLocalDataSourceProvider).clear();
// ref.read(authNotifierProvider.notifier).reset();
