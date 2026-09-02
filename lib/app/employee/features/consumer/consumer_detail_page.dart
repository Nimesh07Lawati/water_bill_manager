import 'package:flutter/material.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_colors.dart';
import 'package:water_bill_manager/app/employee/features/consumer/data/consumer_model.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_text_style.dart';

class ConsumerDetailPage extends StatelessWidget {
  final Consumer consumer;
  const ConsumerDetailPage({super.key, required this.consumer});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Consumer Details',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          consumer.id,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// Generate bill button
                  ElevatedButton.icon(
                    onPressed: () {
                      // TODO: navigate to generate bill page
                    },
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Bill'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      textStyle: AppTypography.apply(
                        const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Profile card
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
                      child: Row(
                        children: [
                          /// Avatar
                          Container(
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
                            child: Center(
                              child: Text(
                                consumer.name.substring(0, 1).toUpperCase(),
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 16),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  consumer.name,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                _WhiteInfoRow(
                                  icon: Icons.location_on_outlined,
                                  label: consumer.address,
                                ),
                                const SizedBox(height: 3),
                                _WhiteInfoRow(
                                  icon: Icons.phone_outlined,
                                  label: consumer.phone,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    _WhiteBadge(label: consumer.id),
                                    const SizedBox(width: 8),
                                    _WhiteBadge(
                                      label: consumer.isPaid
                                          ? 'Paid'
                                          : 'Unpaid',
                                      color: consumer.isPaid
                                          ? Colors.green.shade300
                                          : AppColors.error.withValues(
                                              alpha: 0.85,
                                            ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// Meter reading + Due amount row
                    Row(
                      children: [
                        /// Meter reading
                        Expanded(
                          child: _StatCard(
                            icon: Icons.speed_rounded,
                            iconColor: theme.colorScheme.primary,
                            value: '1,245 L',
                            label: 'Current Reading',
                            sublabel: 'Prev: 1,102 L',
                            sublabelColor: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 12),

                        /// Due amount
                        Expanded(
                          child: _StatCard(
                            icon: Icons.receipt_long_outlined,
                            iconColor: consumer.isPaid
                                ? Colors.green
                                : AppColors.error,
                            value: consumer.isPaid
                                ? 'Cleared'
                                : 'Rs. ${consumer.dueAmount.toStringAsFixed(0)}',
                            valueColor: consumer.isPaid
                                ? Colors.green
                                : AppColors.error,
                            label: 'Amount Due',
                            sublabel: consumer.isPaid
                                ? 'No outstanding bills'
                                : 'Due: Jul 1, 2025',
                            sublabelColor: consumer.isPaid
                                ? Colors.green
                                : AppColors.error,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// Last bill date info strip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.colorScheme.outline.withValues(
                            alpha: 0.12,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.5,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Last bill generated on ',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.textTheme.bodySmall?.color
                                  ?.withValues(alpha: 0.6),
                            ),
                          ),
                          Text(
                            consumer.lastBillDate,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    /// Bill history header
                    Row(
                      children: [
                        Text(
                          'Bill History',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '4 records',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.textTheme.bodySmall?.color?.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    /// Bill history list
                    Card(
                      child: Column(
                        children: const [
                          _BillHistoryTile(
                            month: 'June 2025',
                            amount: 'Rs. 820',
                            status: 'Paid',
                            date: 'Paid on Jun 15',
                            isPaid: true,
                          ),
                          _BillHistoryTile(
                            month: 'May 2025',
                            amount: 'Rs. 790',
                            status: 'Paid',
                            date: 'Paid on May 12',
                            isPaid: true,
                          ),
                          _BillHistoryTile(
                            month: 'April 2025',
                            amount: 'Rs. 850',
                            status: 'Unpaid',
                            date: 'Due Apr 30',
                            isPaid: false,
                          ),
                          _BillHistoryTile(
                            month: 'March 2025',
                            amount: 'Rs. 760',
                            status: 'Paid',
                            date: 'Paid on Mar 10',
                            isPaid: true,
                            isLast: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Supporting widgets ────────────────────────────────────────────────────────

class _WhiteInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _WhiteInfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13, color: Colors.white.withValues(alpha: 0.75)),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
        ),
      ],
    );
  }
}

class _WhiteBadge extends StatelessWidget {
  final String label;
  final Color? color;
  const _WhiteBadge({required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color ?? Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: Colors.white),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final Color? valueColor;
  final String label;
  final String sublabel;
  final Color sublabelColor;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.value,
    this.valueColor,
    required this.label,
    required this.sublabel,
    required this.sublabelColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sublabel,
            style: theme.textTheme.labelSmall?.copyWith(
              color: sublabelColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _BillHistoryTile extends StatelessWidget {
  final String month;
  final String amount;
  final String status;
  final String date;
  final bool isPaid;
  final bool isLast;

  const _BillHistoryTile({
    required this.month,
    required this.amount,
    required this.status,
    required this.date,
    required this.isPaid,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = isPaid ? Colors.green : AppColors.error;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isPaid
                      ? Icons.check_circle_outline_rounded
                      : Icons.error_outline_rounded,
                  size: 18,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      month,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      date,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.textTheme.bodySmall?.color?.withValues(
                          alpha: 0.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!isLast)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 1,
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
      ],
    );
  }
}
