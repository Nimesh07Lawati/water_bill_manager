import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';

// ── Stat Chip ─────────────────────────────────────────────────────────────────

class StatChip extends StatelessWidget {
  const StatChip({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 9,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Table Header ──────────────────────────────────────────────────────────────

class TableHeader extends StatelessWidget {
  const TableHeader({super.key, required this.columns, required this.color});

  final List<String> columns;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
      ),
      child: Row(
        children: columns
            .map(
              (c) => Expanded(
                child: Text(
                  c,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: color,
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

// ── Table Row ─────────────────────────────────────────────────────────────────

class TableRowReport extends StatelessWidget {
  const TableRowReport({
    super.key,
    required this.cells,
    required this.isEven,
    this.statusIndex,
  });

  final List<String> cells;
  final bool isEven;

  /// If provided, the cell at this index is rendered as a coloured status badge
  final int? statusIndex;

  static Color _statusColor(String status, BuildContext context) {
    return switch (status.toLowerCase()) {
      'paid' || 'active' => AppColors.success,
      'unpaid' || 'inactive' => AppColors.warning,
      'overdue' => AppColors.error,
      _ => Theme.of(context).colorScheme.onSurfaceVariant,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: isEven
            ? theme.colorScheme.surfaceContainerLow
            : theme.colorScheme.surface,
      ),
      child: Row(
        children: List.generate(cells.length, (i) {
          final cell = cells[i];
          final isStatus = statusIndex == i;
          final statusColor = isStatus ? _statusColor(cell, context) : null;

          return Expanded(
            child: isStatus
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor!.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      cell,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 9,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                : Text(
                    cell,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
          );
        }),
      ),
    );
  }
}
