// lib/app/app_core/widgets/page_heading.dart

import 'package:flutter/material.dart';

/// A page's name, rendered in the body rather than in an [AppBar].
///
/// Every bottom-nav destination used to carry its own AppBar purely to show a
/// title. Once the shell started pinning [HomeTopBar] above them, that second
/// bar put roughly 106pt of chrome between the status bar and the first row of
/// content — so the title moved into the page and the bar went away.
///
/// The type is deliberately the same `titleLarge` / w700 / onSurface those
/// AppBars used, so the heading reads identically; only the bar around it is
/// gone.
class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key, this.trailing});

  final String title;

  /// Optional control pinned to the right of the title, for pages that had
  /// AppBar actions to keep.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
