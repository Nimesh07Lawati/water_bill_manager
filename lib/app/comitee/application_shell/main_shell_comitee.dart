// lib/app/admin/presentation/shell/main_shell_admin.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:water_bill_manager/app/app_core/constants/routes/app_routes.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_text_style.dart';
import 'package:water_bill_manager/app/app_core/widgets/dashboard_widgets.dart';

class MainShellAdmin extends StatelessWidget {
  final Widget child;
  const MainShellAdmin({super.key, required this.child});

  // Consumers is deliberately absent: it's one tap away from the home
  // dashboard (quick action + section card), so spending a nav slot on it
  // left Profile with nowhere to live.
  static const List<_NavItem> _navItems = [
    _NavItem(
      asset: 'assets/app_icons/home_icon.webp',
      label: 'Home',
      path: AppRoutes.adminHome,
    ),
    _NavItem(
      asset: 'assets/app_icons/wallet_icon.webp',
      label: 'Finance',
      path: AppRoutes.adminFinance,
    ),
    _NavItem(
      asset: 'assets/app_icons/reports.webp',
      label: 'Reports',
      path: AppRoutes.adminReports,
    ),
    _NavItem(
      asset: 'assets/app_icons/profile_icon.webp',
      label: 'Profile',
      path: AppRoutes.adminProfile,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final location = GoRouterState.of(context).matchedLocation;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (!location.startsWith(AppRoutes.adminHome)) {
          context.go(AppRoutes.adminHome);
        }
      },
      child: Scaffold(
        // The branded header is shell chrome, not page chrome. It used to
        // live inside the home page alone, so the language pill, theme toggle
        // and logout disappeared the moment you tapped another nav
        // destination. Hoisting it here gives every destination the same
        // header, pinned while the page below scrolls.
        //
        // SafeArea belongs here rather than in each page: it strips the
        // status-bar inset from the MediaQuery handed down, so the nested
        // page Scaffolds — and the AppBars several of them carry — do not pad
        // for it a second time.
        // The status-bar inset is taken *inside* the header's own paint,
        // not above it. Padding the whole header down left the scaffold
        // background showing through the status-bar strip as a separate,
        // darker band (#0F172A against the header's #1E293B in dark mode),
        // which reads as the header being clipped off at the top.
        body: Column(
          children: [
            ColoredBox(
              color: theme.colorScheme.surface,
              child: const SafeArea(bottom: false, child: HomeTopBar()),
            ),
            // The SafeArea above only covers the header, so the inset is
            // still in the MediaQuery handed to the page below. Strip it
            // here, or the nested page Scaffolds — and the AppBars several
            // of them carry — pad for the status bar a second time.
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: child,
              ),
            ),
          ],
        ),

        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton(
          onPressed: () => _showAddOptionsSheet(context),
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          elevation: 4,
          shape: const CircleBorder(),
          // Same reason as the employee shell's QR glyph: the asset bleeds
          // to its edges, so it sits well below the 26 the Material icon used.
          child: Image.asset(
            'assets/app_icons/plus.webp',
            width: 18,
            height: 18,
            color: theme.colorScheme.onPrimary,
          ),
        ),

        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 8,
          color: theme.colorScheme.surface,
          elevation: 0,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                _buildNavItem(context, theme, _navItems[0], location),
                _buildNavItem(context, theme, _navItems[1], location),
                const Expanded(child: SizedBox()),
                _buildNavItem(context, theme, _navItems[2], location),
                _buildNavItem(context, theme, _navItems[3], location),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    ThemeData theme,
    _NavItem item,
    String location,
  ) {
    final isSelected = location.startsWith(item.path);

    return Expanded(
      child: InkWell(
        onTap: () => context.go(item.path),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Circular frame behind the icon
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected
                    ? theme.colorScheme.primary.withValues(alpha: 0.12)
                    : Colors.transparent,
              ),
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (childWidget, animation) => ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: childWidget),
                ),
                // One glyph per destination rather than an
                // outlined/filled pair: these are line assets with no filled
                // variant, so selection reads through the tint and the frame
                // behind it. The switcher still cross-fades, which turns the
                // colour change into a fade instead of a snap.
                child: Image.asset(
                  item.asset,
                  key: ValueKey(isSelected),
                  width: 22,
                  height: 22,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withValues(alpha: 0.45),
                ),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: AppTypography.apply(
                TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface.withValues(alpha: 0.45),
                ),
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  /// Asset path of the destination's line glyph, tinted at render time.
  final String asset;
  final String label;
  final String path;

  const _NavItem({
    required this.asset,
    required this.label,
    required this.path,
  });
}

void _showAddOptionsSheet(BuildContext context) {
  final theme = Theme.of(context);
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Container(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          20 + MediaQuery.paddingOf(sheetContext).bottom,
        ),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              'Add New',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            /* const SizedBox(height: 16),
            _AddOptionCard(
              icon: Icons.person_add_rounded,
              title: 'Add Consumer',
              subtitle: 'Register a new consumer',
              onTap: () {
                Navigator.pop(sheetContext);
                context.push(AppRoutes.adminAddConsumer);
              },
            ),*/
            const SizedBox(height: 12),
            _AddOptionCard(
              icon: Icons.payment_sharp,
              title: 'Add Water Expense',
              subtitle: 'Record an expense for the water department',
              onTap: () {
                Navigator.pop(sheetContext);
                context.push(AppRoutes.adminAddWaterExpense);
              },
            ),
            const SizedBox(height: 12),
            _AddOptionCard(
              icon: Icons.payments_rounded,
              title: 'Add Water Income',
              subtitle: 'Record income from a consumer',
              onTap: () {
                Navigator.pop(sheetContext);
                context.push(AppRoutes.adminAddWaterIncome);
              },
            ),
            const SizedBox(height: 12),
            _AddOptionCard(
              icon: Icons.person_add_rounded,
              title: 'Add Staff',
              subtitle: 'Register a new staff member',
              onTap: () {
                Navigator.pop(sheetContext);
                context.push(AppRoutes.adminAddStaff);
              },
            ),
          ],
        ),
      );
    },
  );
}

class _AddOptionCard extends StatelessWidget {
  const _AddOptionCard({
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
    return Material(
      color: theme.colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.12),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: theme.colorScheme.primary, size: 22),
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
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
