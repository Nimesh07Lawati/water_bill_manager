// lib/app/comitee/features/reports/report_record_card.dart

import 'package:flutter/material.dart';

/// One row of a report, laid out down the screen instead of across it.
///
/// The previews used to be `DataTable`s inside a horizontal scroll view. With
/// five or six columns that does not fit a phone: you had to drag sideways to
/// read a single record, and the outstanding amount — the number the whole
/// report exists for — sat off the right edge.
///
/// This is the same label/value card the bill, payment and consumer lists
/// already use, so a report now reads like the rest of the app. The PDF still
/// prints a proper table; a preview only has to let someone check the figures
/// before exporting.
class ReportRecordCard extends StatelessWidget {
  const ReportRecordCard({
    super.key,
    required this.title,
    required this.rows,
    this.subtitle,
    this.leading,
    this.trailing,
  });

  /// The line that identifies the record — a consumer name, a bill number.
  final String title;

  final String? subtitle;
  final Widget? leading;

  /// Pinned to the title line, for a per-row action.
  final Widget? trailing;

  final List<ReportField> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 10)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 8),
          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),
          const SizedBox(height: 6),

          for (var i = 0; i < rows.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == rows.length - 1 ? 0 : 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      rows[i].label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      rows[i].value,
                      textAlign: TextAlign.right,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: rows[i].emphasis
                            ? FontWeight.w700
                            : FontWeight.w600,
                        color: rows[i].color,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A label/value pair inside a [ReportRecordCard].
class ReportField {
  const ReportField(
    this.label,
    this.value, {
    this.color,
    this.emphasis = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool emphasis;
}
