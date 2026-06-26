import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/comitee/presentation/data/admin_finance_model.dart';

// ── MonthBar data class (shared with screen) ──────────────────────────────────
class MonthBar {
  final String label;
  final double income;
  final double expense;
  const MonthBar({
    required this.label,
    required this.income,
    required this.expense,
  });
}

// ── Summary Tab ───────────────────────────────────────────────────────────────
class SummaryTab extends StatelessWidget {
  const SummaryTab({
    super.key,
    required this.income,
    required this.expense,
    required this.chartData,
    required this.incomeBreakdown,
    required this.expenseBreakdown,
    required this.activeFilter,
  });

  final double income;
  final double expense;
  final List<MonthBar> chartData;
  final Map<String, double> incomeBreakdown;
  final Map<String, double> expenseBreakdown;
  final String activeFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final net = income - expense;
    final isProfit = net >= 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.filter_list_rounded, size: 14),
              const SizedBox(width: 6),
              Text(
                activeFilter,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Net Balance Hero
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isProfit
                    ? [const Color(0xFF1B5E20), const Color(0xFF388E3C)]
                    : [const Color(0xFF7F0000), const Color(0xFFC62828)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Net Balance',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Rs. ${net.abs().toStringAsFixed(0)}',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      isProfit
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 14,
                      color: Colors.white70,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isProfit ? 'Surplus' : 'Deficit',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _NetStat(
                        label: 'Total Income',
                        value: 'Rs. ${income.toStringAsFixed(0)}',
                        icon: Icons.arrow_upward_rounded,
                        color: Colors.greenAccent.shade200,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 36,
                      color: Colors.white24,
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    Expanded(
                      child: _NetStat(
                        label: 'Total Expense',
                        value: 'Rs. ${expense.toStringAsFixed(0)}',
                        icon: Icons.arrow_downward_rounded,
                        color: Colors.redAccent.shade100,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Text(
            '6-Month Overview',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          FinanceBarChart(data: chartData),
          const SizedBox(height: 24),

          if (incomeBreakdown.isNotEmpty) ...[
            BreakdownSection(
              title: 'Income Breakdown',
              breakdown: incomeBreakdown,
              total: income,
              color: const Color(0xFF2E7D32),
            ),
            const SizedBox(height: 20),
          ],
          if (expenseBreakdown.isNotEmpty)
            BreakdownSection(
              title: 'Expense Breakdown',
              breakdown: expenseBreakdown,
              total: expense,
              color: const Color(0xFFC62828),
            ),
        ],
      ),
    );
  }
}

// ── Net Stat ──────────────────────────────────────────────────────────────────
class _NetStat extends StatelessWidget {
  const _NetStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ── Bar Chart ─────────────────────────────────────────────────────────────────
class FinanceBarChart extends StatelessWidget {
  const FinanceBarChart({super.key, required this.data});

  final List<MonthBar> data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxVal = data.fold<double>(
      0,
      (m, b) => [m, b.income, b.expense].reduce((a, b) => a > b ? a : b),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _LegendDot(color: const Color(0xFF2E7D32), label: 'Income'),
              const SizedBox(width: 16),
              _LegendDot(color: const Color(0xFFC62828), label: 'Expense'),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.map((bar) {
                final incH = maxVal == 0 ? 0.0 : (bar.income / maxVal) * 120;
                final expH = maxVal == 0 ? 0.0 : (bar.expense / maxVal) * 120;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _Bar(height: incH, color: const Color(0xFF2E7D32)),
                          const SizedBox(width: 3),
                          _Bar(height: expH, color: const Color(0xFFC62828)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        bar.label,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.height, required this.color});
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 500),
    curve: Curves.easeOut,
    width: 12,
    height: height.clamp(2.0, 120.0),
    decoration: BoxDecoration(
      color: color,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
    ),
  );
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}

// ── Breakdown Section (also used by TransactionTab) ───────────────────────────
class BreakdownSection extends StatelessWidget {
  const BreakdownSection({
    super.key,
    required this.title,
    required this.breakdown,
    required this.total,
    required this.color,
  });

  final String title;
  final Map<String, double> breakdown;
  final double total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.12),
            ),
          ),
          child: Column(
            children: breakdown.entries.map((entry) {
              final pct = total == 0 ? 0.0 : entry.value / total;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.key,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          'Rs. ${entry.value.toStringAsFixed(0)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 8),
                        SizedBox(
                          width: 36,
                          child: Text(
                            '${(pct * 100).toStringAsFixed(0)}%',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.end,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        minHeight: 6,
                        backgroundColor: color.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
