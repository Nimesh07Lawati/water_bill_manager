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
      asset: 'assets/app_icons/home_icon.webp',
      label: 'Home',
      path: AppRoutes.employeeHome,
    ),
    _NavItem(
      asset: 'assets/app_icons/invoice.webp',
      label: 'Billing',
      path: AppRoutes.adminWaterBilling,
    ),
    _NavItem(
      asset: 'assets/app_icons/credit-card.webp',
      label: 'Payments',
      path: AppRoutes.adminWaterPayment,
    ),
    _NavItem(
      asset: 'assets/app_icons/profile_icon.webp',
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
          onPressed: () => context.push(AppRoutes.employeeQrscanner),
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          elevation: 4,
          shape: const CircleBorder(),
          // Sized under the Material icon it replaces: this asset is drawn
          // edge to edge, while a Material glyph carries its own padding
          // inside the box, so matching 28 would render visibly larger.
          child: Image.asset(
            'assets/app_icons/qr.webp',
            width: 24,
            height: 24,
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
