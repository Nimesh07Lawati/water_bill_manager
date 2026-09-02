// lib/app/app_core/widgets/dashboard_widgets.dart
//
// The shared building blocks for the admin and employee home dashboards.
// Both pages are the same design — a branded top bar, a gradient profile
// card, a 3×2 stat grid, a row of quick actions and a stack of section
// shortcuts — so the widgets live here rather than being rewritten per role.
// Only the *content* differs between the two pages.

import 'dart:math' as math;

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
                    fontSize: 15,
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
    this.roleLabel = '',
  });

  final String name;
  final List<DashboardInfo> info;
  final String roleLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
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
        crossAxisAlignment: CrossAxisAlignment.center,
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
                  maxLines: 2,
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
/// The frame does one thing: tapping anywhere on it opens the photo
/// picker. It used to double as the way into the profile page, which made
/// the camera badge a lie about half the circle — profile now has its own
/// bottom-nav destination, so the frame is purely the photo control.
class _AvatarWithRole extends ConsumerWidget {
  const _AvatarWithRole({required this.initial, required this.role});

  final String initial;
  final String role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final photo = ref.watch(profilePhotoProvider).value;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: photo == null ? 'Add photo' : 'Change photo',
          child: GestureDetector(
            onTap: () => showProfilePhotoSheet(context, ref),
            child: Container(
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
                  child: photo == null
                      ? _Initial(initial: initial)
                      : Image.file(
                          photo,
                          fit: BoxFit.cover,
                          // The stored file can go missing (app data
                          // cleared, backup restored); fall back to the
                          // placeholder rather than a broken-image box.
                          errorBuilder: (_, _, _) => _Initial(initial: initial),
                        ),
                ),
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

/// The fallback glyph when no photo is set. Always a generic profile-icon
/// placeholder (rather than the user's initial), so the empty state reads
/// as "no photo yet" instead of looking like a finished avatar.
class _Initial extends StatelessWidget {
  const _Initial({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.person_rounded,
        size: 38,
        color: Colors.white.withValues(alpha: 0.9),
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
              maxLines: 2,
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

// Tile geometry. The row height is derived from these rather than pinned to a
// constant, because a constant can only ever be right for one script at one
// text scale: the old 108pt extent left exactly 88pt for content and English
// needed exactly 88pt, so the tiles overflowed by 2–4pt the moment the
// language pill flipped to Nepali — Devanagari line boxes run taller than
// Latin at the same font size. Measuring the strings the grid is about to
// render keeps it right for either language, and for the user's text scale.
const double _statIconSize = 38;
const double _statIconGap = 9;
const double _statLabelGap = 3;
const double _statCardPadding = 10;

TextStyle? _statLabelStyle(ThemeData theme) => theme.textTheme.bodySmall
    ?.copyWith(fontSize: 13, color: theme.colorScheme.onSurfaceVariant);

TextStyle? _statValueStyle(ThemeData theme, Color color) => theme
    .textTheme
    .bodyMedium
    ?.copyWith(fontSize: 15, fontWeight: FontWeight.w600, color: color);

/// Three-across grid of stat tiles. Uses a fixed row height rather than an
/// aspect ratio so the tiles keep their proportions on any screen width.
class DashboardStatGrid extends StatelessWidget {
  const DashboardStatGrid({super.key, required this.stats});

  final List<DashboardStat> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context);

    double tallestLine(TextStyle? style, Iterable<String> samples) {
      var tallest = 0.0;
      for (final sample in samples) {
        final painter = TextPainter(
          text: TextSpan(text: sample, style: style),
          textDirection: Directionality.of(context),
          textScaler: textScaler,
          maxLines: 1,
        )..layout();
        tallest = math.max(tallest, painter.height);
        painter.dispose();
      }
      return tallest;
    }

    // Colour never affects metrics, so the value line is measured with the
    // plain surface colour rather than each tile's accent.
    final mainAxisExtent =
        _statCardPadding * 2 +
        _statIconSize +
        _statIconGap +
        tallestLine(_statLabelStyle(theme), stats.map((s) => s.label)) +
        _statLabelGap +
        tallestLine(
          _statValueStyle(theme, theme.colorScheme.onSurface),
          stats.map((s) => s.value ?? '—'),
        );

    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: mainAxisExtent,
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

    // A missing value is chrome, not data — an em dash tinted like a real
    // figure would read as a number that failed to render.
    final hasValue = stat.value != null;
    final valueColor = hasValue
        ? readableOn(theme.colorScheme.surface, stat.color)
        : theme.colorScheme.onSurfaceVariant;

    return DecoratedBox(
      decoration: dashboardCardDecoration(theme),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 6,
          vertical: _statCardPadding,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: _statIconSize,
              height: _statIconSize,
              decoration: BoxDecoration(
                color: stat.color,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(stat.icon, size: 20, color: Colors.white),
            ),
            const SizedBox(height: _statIconGap),
            Text(
              stat.label,
              textAlign: TextAlign.center,
              style: _statLabelStyle(theme),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: _statLabelGap),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                stat.value ?? '—',
                style: _statValueStyle(theme, valueColor),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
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
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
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
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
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
        fontSize: 18,
      ),
    );
  }
}

/// Darkens or lightens [color] just far enough to clear the WCAG AA 4.5:1
/// body-text ratio against [surface], and returns it unchanged when it
/// already does.
///
/// The stat accents were chosen to sit behind a white icon, where contrast is
/// free. Reused as text they are not safe in either theme: on the light
/// surface the teal, green and amber all land near 3:1, and on the dark
/// surface the indigo, blue and rose drop to 2.5–3:1. Adapting each accent to
/// whichever surface it lands on beats hand-maintaining twelve hex values
/// that would drift the next time the palette moves.
Color readableOn(Color surface, Color color) {
  var adjusted = color;
  final toward = surface.computeLuminance() > 0.5 ? Colors.black : Colors.white;

  for (var t = 0.0; t <= 1.0; t += 0.02) {
    adjusted = Color.lerp(color, toward, t)!;
    if (_contrastRatio(adjusted, surface) >= 4.5) break;
  }
  return adjusted;
}

double _contrastRatio(Color a, Color b) {
  final luminanceA = a.computeLuminance();
  final luminanceB = b.computeLuminance();
  final lighter = math.max(luminanceA, luminanceB);
  final darker = math.min(luminanceA, luminanceB);
  return (lighter + 0.05) / (darker + 0.05);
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
