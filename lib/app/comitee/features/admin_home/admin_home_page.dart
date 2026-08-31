// lib/app/comitee/features/home/presentation/admin_home_screen.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_expense_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/month_summary.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/quick_actions.dart';
import 'package:water_bill_manager/app/comitee/features/widgets/recent_activities.dart';

class AdminHomeScreen extends ConsumerWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final authState = ref.watch(authNotifierProvider);
    final userName = switch (authState) {
      AuthAuthenticated(:final session) => session.claims.name,
      _ => '',
    };

    // --- Firebase name lookup, kept for reference / future Firebase restore ---
    // AuthAuthenticated(:final user) => user.displayName ?? user.email,

    // No date parsing needed here — total income/expense sums every
    // record's amount regardless of calendar system, so the BS/AD
    // ambiguity doesn't affect this widget at all.
    final incomeAsync = ref.watch(waterIncomeNotifierProvider);
    final expenseAsync = ref.watch(waterExpenseNotifierProvider);

    final totalIncome =
        incomeAsync.value?.items.fold<double>(0, (sum, i) => sum + i.amount) ??
        0;
    final totalExpense =
        expenseAsync.value?.items.fold<double>(0, (sum, e) => sum + e.amount) ??
        0;
    final netBalance = totalIncome - totalExpense;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ── Welcome Card ──────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.welcomeBack,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                userName,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),

                        /// ── Profile Avatar ────────────────────────────
                        GestureDetector(
                          onTap: () {
                            context.push(AppRoutes.adminProfile);
                          },
                          child: Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 2,
                              ),
                              color: Colors.white.withValues(alpha: 0.15),
                            ),
                            child: const Icon(
                              Icons.admin_panel_settings_rounded,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    /// ── Income / Expense summary strip ────────────────
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          _HeaderFinanceStat(
                            label: "Income", // was s.monthlyIncome
                            value: s.formatAmount(totalIncome),
                            icon: Icons.arrow_upward_rounded,
                            color: Colors.greenAccent,
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _HeaderFinanceStat(
                            label: "Expense", // was s.monthlyExpense
                            value: s.formatAmount(totalExpense),
                            icon: Icons.arrow_downward_rounded,
                            color: Colors.redAccent.shade100,
                          ),
                          Container(
                            width: 1,
                            height: 36,
                            margin: const EdgeInsets.symmetric(horizontal: 14),
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _HeaderFinanceStat(
                            label: s.netBalance,
                            value: s.formatAmount(netBalance),
                            icon: Icons.account_balance_rounded,
                            color: Colors.amberAccent,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const QuickActionsSection(),
              const SizedBox(height: 20),
              const ThisMonthSummarySection(),
              const SizedBox(height: 20),
              const RecentActivitySection(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Private Widgets ──────────────────────────────────────────────────────────

class _HeaderFinanceStat extends StatelessWidget {
  const _HeaderFinanceStat({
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
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(color: Colors.white70, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
