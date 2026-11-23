// lib/app/employee/presentation/shell/main_shell_employee.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:water_bill_manager/app/app_core/constants/routes/app_routes.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_text_style.dart';
import 'package:water_bill_manager/app/app_core/widgets/dashboard_widgets.dart';

class MainShellEmployee extends StatelessWidget {
  final Widget child;
  const MainShellEmployee({super.key, required this.child});

  static const List<_NavItem> _navItems = [
    _NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
      path: AppRoutes.employeeHome,
    ),
    _NavItem(
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
      label: 'Billing',
      path: AppRoutes.adminWaterBilling,
    ),
    _NavItem(
      icon: Icons.payments_outlined,
      activeIcon: Icons.payments_rounded,
      label: 'Payments',
      path: AppRoutes.adminWaterPayment,
    ),
    _NavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Consumers',
      path: AppRoutes.employeeConsumer,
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
        if (!location.startsWith(AppRoutes.employeeHome)) {
          context.go(AppRoutes.employeeHome);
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
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const HomeTopBar(),
              Expanded(child: child),
            ],
          ),
        ),

        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push(AppRoutes.employeeQrscanner),
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          elevation: 4,
          shape: const CircleBorder(),
          child: const Icon(Icons.qr_code_scanner_rounded, size: 28),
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
                const SizedBox(width: 80),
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
                child: Icon(
                  isSelected ? item.activeIcon : item.icon,
                  key: ValueKey(isSelected),
                  size: 22,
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
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String path;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.path,
  });
}
