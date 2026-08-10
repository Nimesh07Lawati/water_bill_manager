import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/presentation/notifiers/house_hold_list_provider.dart';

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
      builder: (_) => _ConsumerDetailSheet(consumer: consumer),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(householdListProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,

      // ─────────────────────────────────────────────────────────────────────
      // App Bar
      // ─────────────────────────────────────────────────────────────────────
      appBar: AppBar(
        title: const Text('Consumers'),
        centerTitle: false,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      // ─────────────────────────────────────────────────────────────────────
      // Body
      // ─────────────────────────────────────────────────────────────────────
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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

                error: (error, _) => _ErrorView(
                  message: error.toString(),
                  onRetry: () => ref
                      .read(householdListProvider.notifier)
                      .refresh(search: _searchController.text.trim()),
                ),

                data: (data) {
                  if (data.items.isEmpty) {
                    return _EmptyConsumersView(
                      hasSearch: _searchController.text.trim().isNotEmpty,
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

class _ConsumerCard extends StatelessWidget {
  final HouseholdItem item;
  final VoidCallback onTap;

  const _ConsumerCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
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
            // ─────────────────────────────────────────────────────────────
            // Consumer Header
            // ─────────────────────────────────────────────────────────────
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  ),
                  child: Center(
                    child: Text(
                      item.consumerName.isNotEmpty
                          ? item.consumerName.substring(0, 1).toUpperCase()
                          : '?',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.consumerName,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 2),

                      Text(
                        item.consumerId,
                        style: theme.textTheme.bodySmall?.copyWith(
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
                  color: theme.colorScheme.onSurfaceVariant,
                  size: 22,
                ),
              ],
            ),

            const SizedBox(height: 12),

            // ─────────────────────────────────────────────────────────────
            // Location + Phone
            // ─────────────────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _InfoChip(
                    icon: Icons.location_on_outlined,
                    label: 'Ward ${item.wardNumber}, ${item.tole}',
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: _InfoChip(
                    icon: Icons.phone_outlined,
                    label: item.contactNumber,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // ─────────────────────────────────────────────────────────────
            // Meter + Registration
            // ─────────────────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _InfoChip(
                    icon: Icons.speed_outlined,
                    label: 'Meter: ${item.meterNumber}',
                  ),
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: _InfoChip(
                    icon: Icons.calendar_today_outlined,
                    label: item.registrationDate,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Info Chip
// ─────────────────────────────────────────────────────────────────────────────

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _InfoChip({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final resolvedColor =
        color ?? theme.textTheme.bodySmall?.color?.withValues(alpha: 0.6);

    return Row(
      children: [
        Icon(icon, size: 13, color: resolvedColor),

        const SizedBox(width: 5),

        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: resolvedColor),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Empty State
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyConsumersView extends StatelessWidget {
  const _EmptyConsumersView({required this.hasSearch});

  final bool hasSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasSearch
                    ? Icons.search_off_rounded
                    : Icons.person_search_rounded,
                size: 40,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 14),

            Text(
              hasSearch ? 'No consumers found' : 'No consumers registered',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              hasSearch
                  ? 'Try a different search term'
                  : 'Consumers will appear here once registered',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Consumer Detail Sheet
// ─────────────────────────────────────────────────────────────────────────────

class _ConsumerDetailSheet extends StatelessWidget {
  const _ConsumerDetailSheet({required this.consumer});

  final HouseholdItem consumer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = consumer;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          const SizedBox(height: 12),

          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.outline.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          const SizedBox(height: 16),

          // Consumer header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Text(
                      c.consumerName.isNotEmpty
                          ? c.consumerName.substring(0, 1).toUpperCase()
                          : '?',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.consumerName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        c.consumerId,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          Divider(
            height: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),

          // Details
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(
                    icon: Icons.location_on_rounded,
                    label: 'Ward',
                    value: 'Ward ${c.wardNumber}, ${c.tole}',
                    color: theme.colorScheme.primary,
                  ),

                  _DetailRow(
                    icon: Icons.speed_rounded,
                    label: 'Meter Number',
                    value: c.meterNumber,
                    color: theme.colorScheme.primary,
                  ),

                  _DetailRow(
                    icon: Icons.phone_outlined,
                    label: 'Contact',
                    value: c.contactNumber,
                    color: theme.colorScheme.primary,
                  ),

                  _DetailRow(
                    icon: Icons.email_outlined,
                    label: 'Email',
                    value: c.email.isEmpty ? '—' : c.email,
                    color: theme.colorScheme.primary,
                  ),

                  _DetailRow(
                    icon: Icons.people_outline_rounded,
                    label: 'Family Members',
                    value: '${c.familyMember}',
                    color: theme.colorScheme.primary,
                  ),

                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Registered',
                    value: c.registrationDate,
                    color: theme.colorScheme.primary,
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Detail Row
// ─────────────────────────────────────────────────────────────────────────────

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: color),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 2),

                Text(
                  value,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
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

// ─────────────────────────────────────────────────────────────────────────────
// Error View
// ─────────────────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: Colors.redAccent,
            ),

            const SizedBox(height: 12),

            Text(message, textAlign: TextAlign.center),

            const SizedBox(height: 16),

            OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
