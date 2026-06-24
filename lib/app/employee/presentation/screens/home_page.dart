import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_colors.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/app_strings.dart';
import 'package:water_bill_manager/app/app_core/providers/locale_notifiers.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/home_page_stat_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final locale = ref.watch(localeProvider);
    final isNepali = locale.languageCode == 'ne';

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
                    /// ── Language Toggle ───────────────────────────────
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'EN',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: !isNepali
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.45),
                                fontWeight: !isNepali
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            Transform.scale(
                              scale: 0.75,
                              child: Switch(
                                value: isNepali,
                                onChanged: (_) {
                                  ref
                                      .read(localeProvider.notifier)
                                      .state = isNepali
                                      ? const Locale('en')
                                      : const Locale('ne');
                                },
                                activeColor: Colors.white,
                                activeTrackColor: Colors.white.withValues(
                                  alpha: 0.35,
                                ),
                                inactiveThumbColor: Colors.white,
                                inactiveTrackColor: Colors.white.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                            Text(
                              'NP',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isNepali
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.45),
                                fontWeight: isNepali
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// ── User Info + Avatar ────────────────────────────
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
                                'Raman Upanya',
                                style: theme.textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  s.meterReader,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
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
                          child: const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                            size: 38,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// ── Today's Stats ─────────────────────────────────────────
              Text(
                s.todaysOverview,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      icon: Icons.speed_rounded,
                      label: s.readingsDone,
                      value: '12',
                      total: '45',
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.receipt_long_rounded,
                      label: s.billsGenerated,
                      value: '10',
                      total: '45',
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      icon: Icons.pending_actions_rounded,
                      label: s.pending,
                      value: '33',
                      total: '45',
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              /// ── Weekly Stats Strip ────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_view_week_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      s.thisWeek,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const Spacer(),
                    WeekStat(label: s.readings, value: '68'),
                    const SizedBox(width: 16),
                    WeekStat(label: s.bills, value: '61'),
                    const SizedBox(width: 16),
                    WeekStat(
                      label: s.collection,
                      value: 'Rs. 12.4k',
                      highlight: true,
                      color: AppColors.success,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// ── Recent Activity ───────────────────────────────────────
              Row(
                children: [
                  Text(
                    s.recentActivity,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      // TODO: navigate to full activity list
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

              Card(
                child: Column(
                  children: const [
                    ActivityTile(
                      name: 'Raman Upanya',
                      consumerId: 'WB-00421',
                      reading: '1,245 L',
                      time: '10:32 AM',
                      status: ActivityStatus.billed,
                    ),
                    ActivityTile(
                      name: 'Sita Sharma',
                      consumerId: 'WB-00422',
                      reading: '980 L',
                      time: '10:15 AM',
                      status: ActivityStatus.billed,
                    ),
                    ActivityTile(
                      name: 'Hari Prasad',
                      consumerId: 'WB-00423',
                      reading: '1,102 L',
                      time: '09:58 AM',
                      status: ActivityStatus.readingOnly,
                      isLast: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// ── Pending Consumers ─────────────────────────────────────
              Row(
                children: [
                  Text(
                    s.pendingConsumers,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      s.leftCount(33),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Card(
                child: Column(
                  children: const [
                    PendingTile(
                      name: 'Gita Thapa',
                      consumerId: 'WB-00424',
                      address: 'Damak-1, Jhapa',
                    ),
                    PendingTile(
                      name: 'Bikash Rai',
                      consumerId: 'WB-00425',
                      address: 'Damak-6, Jhapa',
                    ),
                    PendingTile(
                      name: 'Sunita Karki',
                      consumerId: 'WB-00426',
                      address: 'Damak-4, Jhapa',
                      isLast: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
