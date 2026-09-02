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
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        // Reached as a bottom-nav tab, so there is no route beneath it to
        // pop back to — an implied back arrow would go nowhere.
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ── Page title ───────────────────────────────────────────
            Text(
              s.adminProfile,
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
                    Icons.admin_panel_settings_rounded,
                    color: theme.colorScheme.primary,
                    size: 34,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Jalayan Kanya',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.administrator,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// ── Settings tiles ──────────────────────────────────────────
            /// A vertically stacked list, full-width rows, rather than a
            /// grid — each tile reads as icon → title/subtitle → chevron.
            Column(
              children: [
                _SettingTile(
                  theme: theme,
                  icon: Icons.person_outline_rounded,
                  title: s.editProfile,
                  subtitle: s.updatePersonalInfo,
                  onTap: () {
                    // TODO: Navigate to edit admin profile
                  },
                ),
                const SizedBox(height: 12),
                _SettingTile(
                  theme: theme,
                  icon: Icons.security_rounded,
                  title: s.changePassword,
                  subtitle: s.updateSecurityCredentials,
                  onTap: () {
                    // TODO: Navigate to change password
                  },
                ),
                const SizedBox(height: 12),
                _SettingTile(
                  theme: theme,
                  icon: Icons.business_center_rounded,
                  title: s.manageEmployees,
                  subtitle: s.viewAndManageEmployees,
                  onTap: () {
                    context.push(AppRoutes.adminStaffList);
                  },
                ),
                const SizedBox(height: 12),
                _SettingTile(
                  theme: theme,
                  icon: Icons.notifications_outlined,
                  title: s.notifications,
                  subtitle: s.manageNotificationPreferences,
                  onTap: () {
                    // TODO: Navigate to notification settings
                  },
                ),
                const SizedBox(height: 12),
                _SettingTile(
                  theme: theme,
                  icon: Icons.help_outline_rounded,
                  title: s.helpAndSupport,
                  subtitle: s.getAssistanceOrContactSupport,
                  onTap: () {
                    // TODO: Navigate to help & support
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// AuthNotifier.logout() clears the stored JWT/refresh token and resets
// the state, which is what drives the router's redirect back to /login.
// --- Firebase logout, kept for reference / future Firebase restore ---
// await ref.read(googleSignInProvider).signOut();
// await ref.read(firebaseAuthProvider).signOut();
//
// NOTE: the logout action previously lived here as its own tile/group.
// It's been removed from this page — wire it up elsewhere (e.g. the top
// bar or a menu) using the same call:
//
// Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
//   final confirmed = await AppLogoutDialog.show(context);
//   if (!confirmed) return;
//   await ref.read(authNotifierProvider.notifier).logout();
//   if (context.mounted) context.go(AppRoutes.login);
// }

// ── Setting tile ─────────────────────────────────────────────────────────────
// Full-width row tile: icon circle, title/subtitle, trailing chevron —
// vertically stacked in the list above instead of a 2-column grid.

class _SettingTile extends StatelessWidget {
  const _SettingTile({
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
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tint.withValues(alpha: 0.1),
              ),
              child: Icon(icon, color: tint, size: 20),
            ),
            const SizedBox(width: 14),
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
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
