// lib/app/app_core/widgets/form_app_bar.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The header every "add …" form wears.
///
/// Flat surface, no tint, left-aligned bold title, rounded back arrow.
///
/// Only pushed routes carry a header at all. The bottom-nav destinations sit
/// under the shell's own HomeTopBar and are named by the nav bar itself, so a
/// second title there was redundant; these screens are not reachable that way
/// and need both the name and somewhere to put the back arrow.
///
/// Factored out because the same fourteen lines had been pasted into seven
/// forms, and three of the copies had already drifted: two showed a close
/// cross instead of a back arrow, and one was a solid primary bar with white
/// text left over from an older design.
class FormAppBar extends StatelessWidget implements PreferredSizeWidget {
  const FormAppBar(this.title, {super.key, this.onBack, this.actions});

  final String title;

  /// Defaults to popping the route.
  final VoidCallback? onBack;

  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      title: Text(
        title,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface,
        ),
      ),
      backgroundColor: theme.colorScheme.surface,
      foregroundColor: theme.colorScheme.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: onBack ?? () => context.pop(),
      ),
      actions: actions,
    );
  }
}
