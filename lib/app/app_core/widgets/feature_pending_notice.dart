// lib/app/app_core/widgets/feature_pending_notice.dart

import 'package:flutter/material.dart';

/// Marks a screen whose backend does not exist yet.
///
/// These pages are built out so the navigation and layout are real and
/// reviewable, but nothing they collect can be stored — the REST API has no
/// endpoints for profile edits, passwords or notification preferences.
///
/// Saying so on the screen is the point. A form that silently discards what
/// you typed is worse than a greyed-out tile, and a password form that
/// appears to succeed is worse again: the admin would believe their password
/// had changed.
class FeaturePendingNotice extends StatelessWidget {
  const FeaturePendingNotice({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Amber rather than the error red: nothing has gone wrong, the work just
    // is not finished.
    const amber = Color(0xFFDD7B14);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: amber.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, size: 18, color: amber),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
