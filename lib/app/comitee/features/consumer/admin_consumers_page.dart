import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/widgets/form_app_bar.dart';
import 'package:water_bill_manager/app/app_core/widgets/state_views.dart';
import 'package:water_bill_manager/app/comitee/features/consumer/consumer_detail_sheet.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/house_hold_list_provider.dart';

class AdminConsumersScreen extends ConsumerStatefulWidget {
  const AdminConsumersScreen({super.key});

  @override
  ConsumerState<AdminConsumersScreen> createState() =>
      _AdminConsumersScreenState();
}

class _AdminConsumersScreenState extends ConsumerState<AdminConsumersScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  Timer? _debounce;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);
    _searchController.addListener(_onSearchChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(householdListProvider.notifier).refresh();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();

    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();

    super.dispose();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Pagination
  // ─────────────────────────────────────────────────────────────────────────

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(householdListProvider.notifier).loadMore();
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Search
  // ─────────────────────────────────────────────────────────────────────────

  void _onSearchChanged() {
    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref
          .read(householdListProvider.notifier)
          .refresh(search: _searchController.text.trim());
    });
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Detail Sheet
  // ─────────────────────────────────────────────────────────────────────────

  void _openDetail(HouseholdItem consumer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ConsumerDetailSheet(consumer: consumer),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(householdListProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      // Pushed full-screen rather than reached from the nav bar, so it
      // carries its own name and back arrow.
      appBar: const FormAppBar('Consumers'),

      // ─────────────────────────────────────────────────────────────────────
      // Body
      // ─────────────────────────────────────────────────────────────────────
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            // ───────────────────────────────────────────────────────────────
            // Consumer Count
            // ───────────────────────────────────────────────────────────────

            // ───────────────────────────────────────────────────────────────
            const SizedBox(height: 12),

            // ───────────────────────────────────────────────────────────────
            // Consumer List
            // ───────────────────────────────────────────────────────────────
            Expanded(
              child: state.when(
                loading: () => const Center(child: CircularProgressIndicator()),

                error: (error, _) => AppErrorView(
                  message: error.toString(),
                  onRetry: () => ref
                      .read(householdListProvider.notifier)
                      .refresh(search: _searchController.text.trim()),
                ),

                data: (data) {
                  if (data.items.isEmpty) {
                    final hasSearch = _searchController.text.trim().isNotEmpty;
                    return AppEmptyView(
                      icon: hasSearch
                          ? Icons.search_off_rounded
                          : Icons.person_search_rounded,
                      title: hasSearch
                          ? 'No consumers found'
                          : 'No consumers registered',
                      message: hasSearch
                          ? 'Try a different search term'
                          : 'Consumers will appear here once registered',
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => ref
                        .read(householdListProvider.notifier)
                        .refresh(search: _searchController.text.trim()),

                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount:
                          data.items.length + (data.isLoadingMore ? 1 : 0),

                      separatorBuilder: (_, _) => const SizedBox(height: 10),

                      itemBuilder: (context, index) {
                        // Loading more
                        if (index >= data.items.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          );
                        }

                        final item = data.items[index];

                        return _ConsumerCard(
                          item: item,
                          onTap: () => _openDetail(item),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Consumer Card
// ─────────────────────────────────────────────────────────────────────────────
// Matches the employee consumers list card: circular initial avatar, name +
// consumer id, divider, then a clean label/value table.

class _ConsumerCard extends StatelessWidget {
  final HouseholdItem item;
  final VoidCallback onTap;

  const _ConsumerCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          children: [
            // ── Header: avatar | name + consumer id | chevron ──────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      item.consumerName.isNotEmpty
                          ? item.consumerName.substring(0, 1).toUpperCase()
                          : '?',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.consumerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        item.consumerId,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(
              height: 1,
              color: theme.colorScheme.outline.withValues(alpha: 0.1),
            ),
            const SizedBox(height: 8),

            // ── Fields — table format, matches bill/staff tiles ────────
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1),
                1: FlexColumnWidth(1.4),
              },
              children: [
                appTableRow(
                  theme,
                  'Location',
                  'Ward ${item.wardNumber}, ${item.tole}',
                ),
                appTableRow(theme, 'Contact', item.contactNumber),
                appTableRow(theme, 'Meter', item.meterNumber),
                appTableRow(
                  theme,
                  'Registered',
                  item.registrationDate,
                  isLast: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
