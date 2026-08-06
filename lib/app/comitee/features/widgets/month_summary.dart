import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/utility/date_normalizer.dart';
import 'package:water_bill_manager/app/comitee/features/bill/data/water_bill_model.dart';
import 'package:water_bill_manager/app/comitee/features/bill/presentation/water_billing_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/finance/presentation/water_income_notifier.dart';
import 'package:water_bill_manager/app/comitee/features/payment/model/water_payment_model.dart';
import 'package:water_bill_manager/app/comitee/features/payment/presentation/water_payment_notifier.dart';

/// True if [rawDate] (BS or AD string) falls in the current BS month.
bool _isThisBsMonth(String rawDate) {
  final bs = DateNormalizer.normalizeToBs(rawDate);
  if (bs == null) return false;
  final now = NepaliDateTime.now();
  return bs.year == now.year && bs.month == now.month;
}

class ThisMonthSummarySection extends ConsumerWidget {
  const ThisMonthSummarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);

    final billingAsync = ref.watch(waterBillingNotifierProvider);
    final paymentAsync = ref.watch(waterPaymentNotifierProvider);
    final incomeAsync = ref.watch(waterIncomeNotifierProvider);

    final isLoading =
        (billingAsync.isLoading && !billingAsync.hasValue) ||
        (paymentAsync.isLoading && !paymentAsync.hasValue) ||
        (incomeAsync.isLoading && !incomeAsync.hasValue);

    // Bills generated this month, and bills currently unpaid overall
    // (pending isn't scoped to "this month" — an overdue bill from last
    // month is still pending today).
    final allBills = billingAsync.value?.items ?? <WaterBillingModel>[];
    final billsThisMonth = allBills
        .where((b) => _isThisBsMonth(b.billDate))
        .length;
    final pendingBills = allBills
        .where((b) => b.billStatus != BillStatus.paid)
        .length;

    // Collection this month = payments + income, both filtered to the
    // current BS month.
    final paymentsThisMonth =
        (paymentAsync.value?.items ?? <WaterPaymentModel>[])
            .where((p) => _isThisBsMonth(p.paymentDate))
            .fold<double>(0, (sum, p) => sum + p.paidAmount);
    final incomeThisMonth = (incomeAsync.value?.items ?? [])
        .where((i) => _isThisBsMonth(i.incomeDate))
        .fold<double>(0, (sum, i) => sum + i.amount);
    final collectionThisMonth = paymentsThisMonth + incomeThisMonth;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              s.thisMonthSummary,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                // TODO: navigate to full reports
              },
              child: Text(
                s.viewAll,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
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
          child: isLoading
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              : Column(
                  children: [
                    SummaryRow(
                      // TODO: replace with real meter-reading count once
                      // the list/filter repo method is available.
                      label: s.readings,
                      value: '—',
                      icon: Icons.speed_rounded,
                      color: theme.colorScheme.primary,
                    ),
                    const Divider(height: 20),
                    SummaryRow(
                      label: s.billsGenerated,
                      value: s.formatNumber(billsThisMonth),
                      icon: Icons.receipt_long_rounded,
                      color: AppColors.success,
                    ),
                    const Divider(height: 20),
                    SummaryRow(
                      label: s.collection,
                      value: s.formatAmount(collectionThisMonth),
                      icon: Icons.payments_rounded,
                      color: Colors.teal,
                    ),
                    const Divider(height: 20),
                    SummaryRow(
                      label: s.pending,
                      value: s.formatNumber(pendingBills),
                      icon: Icons.pending_actions_rounded,
                      color: AppColors.warning,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class SummaryRow extends StatelessWidget {
  const SummaryRow({
    super.key,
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
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 12),
        Text(label, style: theme.textTheme.bodyMedium),
        const Spacer(),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
