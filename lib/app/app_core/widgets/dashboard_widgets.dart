// lib/app/app_core/widgets/dashboard_widgets.dart
//
// The shared building blocks for the admin and employee home dashboards.
// Both pages are the same design — a branded top bar, a gradient profile
// card, a 3×2 stat grid, a row of quick actions and a stack of section
// shortcuts — so the widgets live here rather than being rewritten per role.
// Only the *content* differs between the two pages.

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/features/profile_photo/profile_photo_provider.dart';
import 'package:water_bill_manager/app/app_core/features/profile_photo/profile_photo_sheet.dart';
import 'package:water_bill_manager/app/app_core/providers/theme_mode_providers.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/widgets/elite_space_logo.dart';

// TODO(api): the session JWT carries only name / email / role, and there's
// no institution or profile endpoint in ApiConstants yet — so the
// committee's address and phone live here rather than coming down with the
// login. The JWT *does* carry institutionId, so a GetInstitution endpoint
// would let both dashboards show the real details per committee. Delete
// these once one exists; DashboardProfileCard drops any row whose text is
// empty, so nothing breaks in the meantime.
const String committeeAddress = 'Letang-1, Morang';
const String committeePhone = '9852074339';

// ── Top bar ──────────────────────────────────────────────────────────────────

/// Branding on the left, then the language pill, theme toggle and logout.
/// Sits above the scroll view rather than inside it, so it stays put.
class HomeTopBar extends ConsumerWidget {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isNepali = ref.watch(localeProvider).languageCode == 'ne';

    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark
        ? true
        : themeMode == ThemeMode.light
        ? false
        : theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.12),
          ),
        ),
      ),
      child: Row(
        children: [
          const EliteSpaceLogo(size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Developed by:',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  'EliteSpace',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _LanguagePill(
            isNepali: isNepali,
            onChanged: () => ref.read(localeProvider.notifier).state = isNepali
                ? const Locale('en')
                : const Locale('ne'),
          ),
          _BarIconButton(
            tooltip: isDark ? 'Light mode' : 'Dark mode',
            icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            onTap: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
          _BarIconButton(
            tooltip: 'Log out',
            icon: Icons.logout_rounded,
            onTap: () => _handleLogout(context, ref),
          ),
        ],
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

/// Compact icon button — the stock IconButton reserves a 48pt tap target
/// each, which eats the width the brand name needs.
class _BarIconButton extends StatelessWidget {
  const _BarIconButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
          child: Icon(icon, size: 25, color: theme.colorScheme.onSurface),
        ),
      ),
    );
  }
}

/// Two-state EN / ने pill — the selected half carries the filled chip.
class _LanguagePill extends StatelessWidget {
  const _LanguagePill({required this.isNepali, required this.onChanged});

  final bool isNepali;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onChanged,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _half(theme, 'EN', !isNepali),
            _half(theme, 'ने', isNepali),
          ],
        ),
      ),
    );
  }

  Widget _half(ThemeData theme, String label, bool selected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? theme.colorScheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: selected
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

// ── Profile card ─────────────────────────────────────────────────────────────

/// One icon + text line inside [DashboardProfileCard]. A row with empty
/// text renders nothing, so callers can pass fields that aren't populated
/// yet without guarding each one.
class DashboardInfo {
  const DashboardInfo({required this.icon, required this.text});

  final IconData icon;
  final String text;
}

/// Gradient identity card — name, contact lines, and a ringed initial
/// avatar with the role pill beneath it.
class DashboardProfileCard extends StatelessWidget {
  const DashboardProfileCard({
    super.key,
    required this.name,
    required this.info,
    required this.onAvatarTap,
    this.roleLabel = '',
  });

  final String name;
  final List<DashboardInfo> info;
  final VoidCallback onAvatarTap;
  final String roleLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 18, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(primary, Colors.black, 0.08)!,
            Color.lerp(primary, Colors.white, 0.22)!,
          ],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? '—' : name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 23,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                for (final row in info)
                  _InfoRow(icon: row.icon, text: row.text),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _AvatarWithRole(
            initial: name.isEmpty ? '?' : name.characters.first.toUpperCase(),
            role: roleLabel,
            onTap: onAvatarTap,
          ),
        ],
      ),
    );
  }
}

/// Ringed avatar showing the user's device-local photo (or their initial
/// when there isn't one), with a camera strip across its lower edge and the
/// role pill tucked underneath.
///
/// Two tap targets, matching what the design already implies: the camera
/// strip opens the photo picker, the rest of the circle still opens the
/// profile page.
class _AvatarWithRole extends ConsumerWidget {
  const _AvatarWithRole({
    required this.initial,
    required this.role,
    required this.onTap,
  });

  final String initial;
  final String role;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final photo = ref.watch(profilePhotoProvider).value;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.9),
              width: 2.5,
            ),
          ),
          child: ClipOval(
            child: ColoredBox(
              color: Colors.white.withValues(alpha: 0.18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GestureDetector(
                    onTap: onTap,
                    child: photo == null
                        ? _Initial(initial: initial)
                        : Image.file(
                            photo,
                            fit: BoxFit.cover,
                            // The stored file can go missing (app data
                            // cleared, backup restored); fall back to the
                            // initial rather than a broken-image box.
                            errorBuilder: (_, _, _) =>
                                _Initial(initial: initial),
                          ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 18,
                    child: GestureDetector(
                      onTap: () => showProfilePhotoSheet(context, ref),
                      child: Tooltip(
                        message: 'Change photo',
                        child: ColoredBox(
                          color: const Color(0xFF0F2A47).withValues(alpha: 0.9),
                          child: const Icon(
                            Icons.photo_camera_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (role.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.verified_user_outlined,
                  size: 13,
                  color: Colors.white,
                ),
                const SizedBox(width: 5),
                Text(
                  role,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The fallback glyph when no photo is set. Nudged up so it stays centred
/// in the part of the circle the camera strip doesn't cover.
class _Initial extends StatelessWidget {
  const _Initial({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Text(
          initial,
          style: theme.textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 24,
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          Icon(icon, size: 17, color: Colors.white.withValues(alpha: 0.85)),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 15,
                color: Colors.white.withValues(alpha: 0.92),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stat grid ────────────────────────────────────────────────────────────────

class DashboardStat {
  const DashboardStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;

  /// Null while the backing request is loading or has failed — rendered as
  /// an em dash rather than a misleading zero.
  final String? value;
  final IconData icon;
  final Color color;
}

/// Three-across grid of stat tiles. Uses a fixed row height rather than an
/// aspect ratio so the tiles keep their proportions on any screen width.
class DashboardStatGrid extends StatelessWidget {
  const DashboardStatGrid({super.key, required this.stats});

  final List<DashboardStat> stats;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 108,
      ),
      itemBuilder: (_, i) => _StatCard(stat: stats[i]),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.stat});

  final DashboardStat stat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: dashboardCardDecoration(theme),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: stat.color,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(stat.icon, size: 20, color: Colors.white),
            ),
            const SizedBox(height: 9),
            Text(
              stat.label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                stat.value ?? '—',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Quick actions ────────────────────────────────────────────────────────────

class DashboardQuickAction {
  const DashboardQuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;

  /// Two short words split with a newline, e.g. 'Add\nStaff'.
  final String label;
  final VoidCallback onTap;
}

/// Four-across row of outlined-icon action cards.
class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({super.key, required this.actions});

  final List<DashboardQuickAction> actions;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 0.85,
      children: [
        for (final action in actions) _QuickActionCard(action: action),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.action});

  final DashboardQuickAction action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: action.onTap,
      borderRadius: BorderRadius.circular(14),
      child: DecoratedBox(
        decoration: dashboardCardDecoration(theme),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(action.icon, size: 26, color: theme.colorScheme.primary),
            const SizedBox(height: 10),
            Text(
              action.label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section shortcut card ────────────────────────────────────────────────────

class DashboardSectionCard extends StatelessWidget {
  const DashboardSectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: DecoratedBox(
        decoration: dashboardCardDecoration(theme),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                ),
                child: Icon(icon, size: 22, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 14,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shared chrome ────────────────────────────────────────────────────────────

/// Section heading above a grid or card stack.
class DashboardSectionTitle extends StatelessWidget {
  const DashboardSectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 20,
      ),
    );
  }
}

/// Shared look for every tile on the dashboards — flat surface, hairline
/// border, and a shadow soft enough to disappear in dark mode.
BoxDecoration dashboardCardDecoration(ThemeData theme) {
  return BoxDecoration(
    color: theme.colorScheme.surface,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.1)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 10,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
