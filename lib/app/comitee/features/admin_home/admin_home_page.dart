// lib/app/comitee/features/admin_home/admin_home_page.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/providers/theme_mode_providers.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/jwt_claims.dart';
import 'package:water_bill_manager/app/comitee/features/activity/presentation/recent_activity_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/water_billing_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/water_payment_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/recent_activities.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/house_hold_list_provider.dart';

// TODO(api): the session JWT carries only name / email / role, and there's
// no institution or profile endpoint in ApiConstants yet — so the
// committee's address and phone live here rather than coming down with the
// login. Delete both the moment an endpoint exists and read them off the
// response instead; _InfoRow already hides itself on an empty string.
const String _committeeAddress = 'Letang-1, Morang';
const String _committeePhone = '9852074339';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);

    final authState = ref.watch(authNotifierProvider);
    final claims = switch (authState) {
      AuthAuthenticated(:final session) => session.claims,
      _ => null,
    };

    final householdAsync = ref.watch(householdListProvider);
    final paymentAsync = ref.watch(waterPaymentNotifierProvider);
    final billingAsync = ref.watch(waterBillingNotifierProvider);
    final incomeAsync = ref.watch(waterIncomeNotifierProvider);
    final expenseAsync = ref.watch(waterExpenseNotifierProvider);

    // NOTE: every money total below folds over the *loaded page* of a
    // paginated list, not the whole dataset — there's no server-side
    // aggregate endpoint yet, so past one page these under-report. Swap
    // each for a dashboard-summary API call once one exists.
    // (Total Households is exact — it reads the server's totalItems.)
    final totalIncome = incomeAsync.value?.items.fold<double>(
      0,
      (sum, i) => sum + i.amount,
    );
    final totalExpense = expenseAsync.value?.items.fold<double>(
      0,
      (sum, e) => sum + e.amount,
    );
    final totalPayment = paymentAsync.value?.items.fold<double>(
      0,
      (sum, p) => sum + p.paidAmount,
    );
    final oldDues = billingAsync.value?.items.fold<double>(
      0,
      (sum, b) => sum + b.outstandingAmount,
    );

    final households = householdAsync.value;
    final newThisMonth = households == null
        ? null
        : _countRegisteredThisBsMonth(households.items);

    final stats = <_StatData>[
      _StatData(
        label: 'Total Households',
        value: households?.totalItems.toString(),
        icon: Icons.checklist_rounded,
        color: const Color(0xFF5B4BE0),
      ),
      _StatData(
        label: 'New This Month',
        value: newThisMonth?.toString(),
        icon: Icons.event_available_rounded,
        color: const Color(0xFF1E9C86),
      ),
      _StatData(
        label: 'Total Payment',
        value: totalPayment == null ? null : s.formatAmount(totalPayment),
        icon: Icons.receipt_rounded,
        color: const Color(0xFF2563EB),
      ),
      _StatData(
        label: 'Total Income',
        value: totalIncome == null ? null : s.formatAmount(totalIncome),
        icon: Icons.arrow_circle_up_rounded,
        color: AppColors.success,
      ),
      _StatData(
        label: 'Total Expenses',
        value: totalExpense == null ? null : s.formatAmount(totalExpense),
        icon: Icons.trending_down_rounded,
        color: const Color(0xFFE11D48),
      ),
      _StatData(
        label: 'Old Dues',
        value: oldDues == null ? null : s.formatAmount(oldDues),
        icon: Icons.schedule_rounded,
        color: const Color(0xFFDD7B14),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _HomeTopBar(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refreshAll(ref),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  children: [
                    _ProfileHeaderCard(claims: claims),

                    const SizedBox(height: 18),

                    /// ── Stat grid (3 × 2) ───────────────────────────────
                    GridView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: stats.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 108,
                          ),
                      itemBuilder: (_, i) => _StatCard(data: stats[i]),
                    ),

                    const SizedBox(height: 26),

                    /// ── Quick actions ───────────────────────────────────
                    Text(
                      s.quickActions,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 4,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.85,
                      children: [
                        _QuickActionCard(
                          icon: Icons.person_add_alt_1_outlined,
                          label: 'Add\nStaff',
                          onTap: () => context.push(AppRoutes.adminAddStaff),
                        ),
                        _QuickActionCard(
                          icon: Icons.arrow_circle_up_outlined,
                          label: 'Add\nIncome',
                          onTap: () =>
                              context.push(AppRoutes.adminAddWaterIncome),
                        ),
                        _QuickActionCard(
                          icon: Icons.arrow_circle_down_outlined,
                          label: 'Add\nExpense',
                          onTap: () =>
                              context.push(AppRoutes.adminAddWaterExpense),
                        ),
                        _QuickActionCard(
                          icon: Icons.receipt_outlined,
                          label: 'Add\nPayment',
                          // Shared add-payment screen — the admin shell has
                          // no separate route of its own for it.
                          onTap: () =>
                              context.push(AppRoutes.employeeAddWaterPayment),
                        ),
                      ],
                    ),

                    const SizedBox(height: 26),

                    /// ── Section shortcuts ───────────────────────────────
                    _SectionCard(
                      icon: Icons.checklist_rounded,
                      title: 'Customers',
                      subtitle: 'View and manage all household customers',
                      // Shell branch — go() so the bottom nav follows along.
                      onTap: () => context.go(AppRoutes.adminConsumer),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'Finance',
                      subtitle: 'Track income, expenses and net balance',
                      onTap: () => context.go(AppRoutes.adminFinance),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      icon: Icons.bar_chart_rounded,
                      title: s.reports,
                      subtitle: 'Bills, collections and due reports',
                      onTap: () => context.go(AppRoutes.adminReports),
                    ),
                    const SizedBox(height: 12),
                    _SectionCard(
                      icon: Icons.groups_rounded,
                      title: s.employees,
                      subtitle: s.viewAndManageEmployees,
                      onTap: () => context.push(AppRoutes.adminStaffList),
                    ),

                    const SizedBox(height: 26),
                    const RecentActivitySection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _refreshAll(WidgetRef ref) async {
  await Future.wait([
    ref.read(householdListProvider.notifier).refresh(),
    ref.read(waterPaymentNotifierProvider.notifier).refresh(),
    ref.read(waterBillingNotifierProvider.notifier).refresh(),
    ref.read(waterIncomeNotifierProvider.notifier).refresh(),
    ref.read(waterExpenseNotifierProvider.notifier).refresh(),
    ref.read(activityNotifierProvider.notifier).refresh(),
  ]);
}

/// Counts households whose BS `registrationDate` falls in the current BS
/// month. The API hands this back as a BS string with either a dot or a
/// dash separator (e.g. "2083.07.08"), so the parts are split by hand —
/// DateTime.parse would throw on a BS year.
int _countRegisteredThisBsMonth(List<HouseholdItem> items) {
  final now = NepaliDateTime.now();
  var count = 0;
  for (final item in items) {
    final parts = item.registrationDate.split(RegExp(r'[.\-/]'));
    if (parts.length < 2) continue;
    if (int.tryParse(parts[0]) == now.year &&
        int.tryParse(parts[1]) == now.month) {
      count++;
    }
  }
  return count;
}

Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
  final confirmed = await AppLogoutDialog.show(context);
  if (!confirmed) return;

  await ref.read(authNotifierProvider.notifier).logout();

  if (context.mounted) {
    context.go(AppRoutes.login);
  }
}

// ── Top bar ──────────────────────────────────────────────────────────────────

class _HomeTopBar extends ConsumerWidget {
  const _HomeTopBar();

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
          Container(
            width: 32,
            height: 32,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.35),
              ),
            ),
            child: Image.asset(
              'assets/app_icons/water-tap.png',
              errorBuilder: (_, _, _) => Icon(
                Icons.water_drop_rounded,
                size: 18,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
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
                  'EliteSpaceNepal',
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

/// Compact icon button — the stock IconButton's 48pt tap target eats the
/// width the brand name needs.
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

// ── Profile header card ──────────────────────────────────────────────────────

class _ProfileHeaderCard extends StatelessWidget {
  const _ProfileHeaderCard({required this.claims});

  final JwtClaims? claims;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    final name = claims?.name ?? '';
    final email = claims?.email ?? '';
    final role = claims?.role ?? '';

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
                const _InfoRow(
                  icon: Icons.location_on_outlined,
                  text: _committeeAddress,
                ),
                _InfoRow(icon: Icons.mail_outline_rounded, text: email),
                const _InfoRow(
                  icon: Icons.call_outlined,
                  text: _committeePhone,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _AvatarWithRole(
            initial: name.isEmpty ? '?' : name.characters.first.toUpperCase(),
            role: role,
            onTap: () => context.push(AppRoutes.adminProfile),
          ),
        ],
      ),
    );
  }
}

/// Ringed initial avatar with a camera strip across its lower edge, and the
/// role pill tucked underneath.
class _AvatarWithRole extends StatelessWidget {
  const _AvatarWithRole({
    required this.initial,
    required this.role,
    required this.onTap,
  });

  final String initial;
  final String role;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Column(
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
                    Center(
                      child: Padding(
                        // Nudged up so the glyph stays centred in the part
                        // of the circle the camera strip doesn't cover.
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
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 18,
                      child: ColoredBox(
                        color: const Color(0xFF0F2A47).withValues(alpha: 0.9),
                        child: const Icon(
                          Icons.photo_camera_rounded,
                          size: 12,
                          color: Colors.white,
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

class _StatData {
  const _StatData({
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

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data});

  final _StatData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: _cardDecoration(theme),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: data.color,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(data.icon, size: 20, color: Colors.white),
            ),
            const SizedBox(height: 9),
            Text(
              data.label,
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
                data.value ?? '—',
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

// ── Quick action card ────────────────────────────────────────────────────────

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: DecoratedBox(
        decoration: _cardDecoration(theme),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 26, color: theme.colorScheme.primary),
            const SizedBox(height: 10),
            Text(
              label,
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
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
        decoration: _cardDecoration(theme),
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

/// Shared look for every tile on this page — flat surface, hairline border,
/// and a shadow soft enough to disappear in dark mode.
BoxDecoration _cardDecoration(ThemeData theme) {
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
