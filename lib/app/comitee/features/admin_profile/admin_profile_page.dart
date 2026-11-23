import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/features/profile_photo/profile_avatar.dart';
import 'package:water_bill_manager/app/app_core/providers/theme_mode_providers.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';

class AdminProfilePage extends ConsumerWidget {
  const AdminProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final isNepali = ref.watch(localeProvider).languageCode == 'ne';

    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark
        ? true
        : themeMode == ThemeMode.light
        ? false
        : theme.brightness == Brightness.dark; // fallback for "system"
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      // No AppBar: it carried no title — the heading is the first thing in
      // the body below — and existed only to hold space under the status bar,
      // which the shell's SafeArea now does.
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ── Avatar + name row ─────────────────────────────────────
            Row(
              children: [
                // Same photo the home dashboard shows, from the same
                // provider — and tappable here too, so the profile page is
                // a place you can actually change it.
                const ProfileAvatar(size: 64),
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

            const SizedBox(height: 24),

            /// ── Sections ────────────────────────────────────────────────
            /// Grouped rather than one long list. The page had five tiles and
            /// a screen of dead space below them; the gap was not a spacing
            /// problem but a missing-content one — Language and Appearance
            /// lived only in the top bar, which is not where anyone looks for
            /// them, and Log out was not reachable from the profile at all.
            _GroupLabel(text: 'Account', theme: theme),
            const SizedBox(height: 10),
            _SettingTile(
              theme: theme,
              icon: Icons.person_outline_rounded,
              title: s.editProfile,
              subtitle: s.updatePersonalInfo,
              onTap: () => context.push(AppRoutes.adminEditProfile),
            ),
            const SizedBox(height: 10),
            _SettingTile(
              theme: theme,
              icon: Icons.security_rounded,
              title: s.changePassword,
              subtitle: s.updateSecurityCredentials,
              onTap: () => context.push(AppRoutes.adminChangePassword),
            ),

            const SizedBox(height: 22),
            _GroupLabel(text: 'Committee', theme: theme),
            const SizedBox(height: 10),
            _SettingTile(
              theme: theme,
              icon: Icons.business_center_rounded,
              title: s.manageEmployees,
              subtitle: s.viewAndManageEmployees,
              onTap: () => context.push(AppRoutes.adminStaffList),
            ),

            const SizedBox(height: 22),
            _GroupLabel(text: s.settings, theme: theme),
            const SizedBox(height: 10),
            _SettingTile(
              theme: theme,
              icon: Icons.translate_rounded,
              title: s.languagePreference,
              subtitle: isNepali ? 'नेपाली' : 'English',
              // Changed in place: a whole screen for one of two values would
              // be more taps than the top-bar pill it duplicates.
              onTap: () => ref.read(localeProvider.notifier).state = isNepali
                  ? const Locale('en')
                  : const Locale('ne'),
              trailing: Text(
                isNepali ? 'ने' : 'EN',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            _SettingTile(
              theme: theme,
              icon: isDarkMode
                  ? Icons.dark_mode_rounded
                  : Icons.light_mode_rounded,
              title: 'Appearance',
              subtitle: isDarkMode ? 'Dark mode' : 'Light mode',
              onTap: () => ref.read(themeModeProvider.notifier).toggle(),
              trailing: Switch(
                value: isDarkMode,
                onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
              ),
            ),
            const SizedBox(height: 10),
            _SettingTile(
              theme: theme,
              icon: Icons.notifications_outlined,
              title: s.notifications,
              subtitle: s.manageNotificationPreferences,
              onTap: () => context.push(AppRoutes.adminNotificationSettings),
            ),

            const SizedBox(height: 22),
            _GroupLabel(text: s.helpAndSupport, theme: theme),
            const SizedBox(height: 10),
            _SettingTile(
              theme: theme,
              icon: Icons.help_outline_rounded,
              title: s.helpAndSupport,
              subtitle: s.getAssistanceOrContactSupport,
              onTap: () => context.push(AppRoutes.helpAndSupport),
            ),
            const SizedBox(height: 10),
            _SettingTile(
              theme: theme,
              icon: Icons.logout_rounded,
              title: s.logout,
              subtitle: s.signOutFromYourAccount,
              isDestructive: true,
              onTap: () => _handleLogout(context, ref),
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

/// Signing out clears the stored JWT, which is what the router watches to
/// send the app back to /login.
Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
  final confirmed = await AppLogoutDialog.show(context);
  if (!confirmed) return;

  await ref.read(authNotifierProvider.notifier).logout();
  if (context.mounted) context.go(AppRoutes.login);
}

// ── Group label ──────────────────────────────────────────────────────────────

class _GroupLabel extends StatelessWidget {
  const _GroupLabel({required this.text, required this.theme});

  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: theme.textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 0.3,
      ),
    );
  }
}

// ── Setting tile ─────────────────────────────────────────────────────────────
// Full-width row tile: icon circle, title/subtitle, trailing chevron —
// vertically stacked in the list above instead of a 2-column grid.

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.theme,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
    this.isDestructive = false,
  });

  final ThemeData theme;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  /// Shown instead of the chevron — a value, or a switch for the rows that
  /// can be changed without leaving the page.
  final Widget? trailing;

  final bool isDestructive;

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
            trailing ??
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
