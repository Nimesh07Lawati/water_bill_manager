import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/house_hold_list_provider.dart';

class ConsumersPage extends ConsumerStatefulWidget {
  const ConsumersPage({super.key});

  @override
  ConsumerState<ConsumersPage> createState() => _ConsumersPageState();
}

class _ConsumersPageState extends ConsumerState<ConsumersPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(householdListProvider.notifier).refresh();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(householdListProvider.notifier).loadMore();
    }
  }

  /// Opens the map focused on this consumer's house. Coordinates are
  /// optional on a household record, so say why nothing happened rather
  /// than pushing a map with no pin to show.
  void _showOnMap(HouseholdItem item) {
    if (!item.hasLocation) {
      SnackbarService.showTop(
        context,
        ref.read(stringsProvider).noLocationFor(item.consumerName),
        icon: Icons.location_off_rounded,
      );
      return;
    }
    context.push(AppRoutes.employeeHouseholdLocation, extra: item);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(householdListProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Expanded(
              child: state.when(
                loading: () => const Center(child: CircularProgressIndicator()),

                error: (error, _) => _ErrorView(
                  message: error.toString(),
                  onRetry: () =>
                      ref.read(householdListProvider.notifier).refresh(),
                ),

                data: (data) {
                  if (data.items.isEmpty) {
                    return const _EmptyConsumersView();
                  }

                  return RefreshIndicator(
                    onRefresh: () =>
                        ref.read(householdListProvider.notifier).refresh(),

                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount:
                          data.items.length + (data.isLoadingMore ? 1 : 0),

                      separatorBuilder: (_, _) => const SizedBox(height: 10),

                      itemBuilder: (context, index) {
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
                          onShowOnMap: () => _showOnMap(item),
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

// ── Consumer card ────────────────────────────────────────────────────────────
// Sized to the bill and payment tiles: same padding, radius and border, and
// three table rows collapsed. Tapping unfolds the rest of the record in
// place rather than pushing a detail page.

class _ConsumerCard extends ConsumerStatefulWidget {
  const _ConsumerCard({required this.item, required this.onShowOnMap});

  final HouseholdItem item;
  final VoidCallback onShowOnMap;

  @override
  ConsumerState<_ConsumerCard> createState() => _ConsumerCardState();
}

class _ConsumerCardState extends ConsumerState<_ConsumerCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final item = widget.item;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      // Keeps the tap ripple and the unfolding rows inside the corners.
      clipBehavior: Clip.antiAlias,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                // ── Header: avatar | name + consumer id | map ───────────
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
                    _MapButton(
                      hasLocation: item.hasLocation,
                      onTap: widget.onShowOnMap,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(
                  height: 1,
                  color: theme.colorScheme.outline.withValues(alpha: 0.1),
                ),
                const SizedBox(height: 8),

                // ── Fields — table format, matches bill tile ────────────
                // Collapsed: meter, where, who to call. The rest of the
                // record unfolds below it.
                Table(
                  columnWidths: const {
                    0: FlexColumnWidth(1),
                    1: FlexColumnWidth(1),
                  },
                  children: [
                    _row(theme, s.meterNumber, item.meterNumber),
                    _row(
                      theme,
                      s.location,
                      s.wardAndTole(s.formatNumber(item.wardNumber), item.tole),
                    ),
                    _row(
                      theme,
                      s.contact,
                      item.contactNumber,
                      isLast: !_isExpanded,
                    ),
                    if (_isExpanded) ...[
                      _row(
                        theme,
                        s.email,
                        item.email.isEmpty ? '—' : item.email,
                      ),
                      _row(
                        theme,
                        s.familyMembers,
                        s.formatNumber(item.familyMember),
                      ),
                      _row(
                        theme,
                        s.registered,
                        item.registrationDate,
                        isLast: true,
                      ),
                    ],
                  ],
                ),

                // ── Expand affordance ───────────────────────────────────
                AnimatedRotation(
                  turns: _isExpanded ? 0.5 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.7,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  TableRow _row(
    ThemeData theme,
    String label,
    String value, {
    bool isLast = false,
  }) {
    return TableRow(
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: theme.colorScheme.outline.withValues(alpha: 0.08),
                ),
              ),
            ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Card map button ───────────────────────────────────────────────────────────

/// Top-right corner of a consumer card: jump to this house on the map.
///
/// Still shown, struck through, for a consumer with no coordinates — the
/// button's presence is what tells a reader the feature exists, and tapping
/// it explains the gap instead of leaving the corner mysteriously empty on
/// some cards.
class _MapButton extends ConsumerWidget {
  const _MapButton({required this.hasLocation, required this.onTap});

  final bool hasLocation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final color = hasLocation
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Tooltip(
      message: hasLocation ? s.showOnMap : s.noLocationSaved,
      child: Material(
        color: color.withValues(alpha: 0.1),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              hasLocation
                  ? Icons.location_on_rounded
                  : Icons.location_off_rounded,
              size: 18,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

class _EmptyConsumersView extends ConsumerWidget {
  const _EmptyConsumersView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);

    return RefreshIndicator(
      onRefresh: () async {
        // This empty state is inside the page, so the refresh
        // can be triggered by pulling the list if needed.
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person_search_rounded,
                    size: 40,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  s.noConsumersFound,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  s.consumersAppearOnceAdded,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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

// ── Error state ───────────────────────────────────────────────────────────────

class _ErrorView extends ConsumerWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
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

            OutlinedButton(onPressed: onRetry, child: Text(s.retry)),
          ],
        ),
      ),
    );
  }
}
