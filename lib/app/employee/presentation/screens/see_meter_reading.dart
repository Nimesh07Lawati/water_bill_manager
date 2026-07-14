import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';
import 'package:water_bill_manager/app/comitee/staff_management/presentation/providers/staff_list_provider.dart';
import 'package:water_bill_manager/app/employee/data/model/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/data/model/meter_reading_list_model.dart'; // update path
import 'package:water_bill_manager/app/employee/data/repo/household_repo.dart';
import 'package:water_bill_manager/app/employee/presentation/notifiers/meter_reading_list_provider.dart';

class MeterReadingList extends ConsumerStatefulWidget {
  const MeterReadingList({super.key});

  @override
  ConsumerState<MeterReadingList> createState() => _MeterReadingListState();
}

class _MeterReadingListState extends ConsumerState<MeterReadingList> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  /// Client-side cache: householdId -> household. The meter reading list
  /// endpoint only returns householdId, not the household's name/meter
  /// number, so we resolve it here once and reuse it for every tile.
  final Map<String, HouseholdItem> _householdCache = {};
  bool _isLoadingHouseholds = false;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
    _loadHouseholdCache();
  }

  Future<void> _loadHouseholdCache() async {
    setState(() => _isLoadingHouseholds = true);

    // Pull enough pages to cover your household count. If you expect more
    // than a few hundred households, replace this with a batch/by-id
    // endpoint instead of paging through everything client-side.
    final repo = ref.read(householdRepositoryProvider);
    var page = 1;
    while (true) {
      final result = await repo.getHouseholdList(
        pageIndex: page,
        pageSize: 100,
      );
      final stop = result.fold((failure) => true, (data) {
        for (final h in data.items) {
          _householdCache[h.id] = h;
        }
        return page >= data.totalPages;
      });
      if (stop) break;
      page++;
    }

    if (mounted) setState(() => _isLoadingHouseholds = false);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 200) {
      ref.read(meterReadingListProvider.notifier).loadMore();
    }
  }

  Future<void> _onSearchChanged(String value) async {
    await ref
        .read(meterReadingListProvider.notifier)
        .refresh(search: value.trim().isEmpty ? null : value.trim());
  }

  Future<void> _onAddReading() async {
    final result = await context.push('/add-meter-reading'); // update route
    if (result != null) {
      await ref.read(meterReadingListProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(meterReadingListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meter Reading List'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _onAddReading,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search by household, meter no...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchCtrl.clear();
                            _onSearchChanged('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
            ),
            Expanded(
              child: state.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _ErrorView(
                  message: error is Failure
                      ? error.displayMessage
                      : 'Something went wrong',
                  onRetry: () =>
                      ref.read(meterReadingListProvider.notifier).refresh(),
                ),
                data: (data) {
                  if (data.items.isEmpty) {
                    return const _EmptyView();
                  }
                  return RefreshIndicator(
                    onRefresh: () =>
                        ref.read(meterReadingListProvider.notifier).refresh(),
                    child: ListView.separated(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount:
                          data.items.length + (data.isLoadingMore ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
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
                        return _MeterReadingTile(
                          item: data.items[index],
                          household:
                              _householdCache[data.items[index].householdId],
                          isResolvingHousehold: _isLoadingHouseholds,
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

class _MeterReadingTile extends StatelessWidget {
  const _MeterReadingTile({
    required this.item,
    required this.household,
    required this.isResolvingHousehold,
  });

  final MeterReadingItem item;
  final HouseholdItem? household;
  final bool isResolvingHousehold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final titleText = household != null
        ? household!.consumerName
        : isResolvingHousehold
        ? 'Loading household…'
        : 'Unknown household';
    final subtitleMeter = household != null
        ? 'Meter ${household!.meterNumber} • '
        : '';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.speed_rounded,
                  color: theme.colorScheme.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleText,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$subtitleMeter${item.previousReading.toStringAsFixed(0)} → ${item.currentReading.toStringAsFixed(0)} • ${item.readingDate}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(isPaid: item.isPaid),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Consumption: ${item.consumptions.toStringAsFixed(0)} units',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              Text(
                'Rs. ${item.amount.toStringAsFixed(2)}',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.isPaid});
  final bool isPaid;

  @override
  Widget build(BuildContext context) {
    final color = isPaid ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isPaid ? 'Paid' : 'Unpaid',
        style: TextStyle(
          color: color.shade700,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.speed_outlined,
              size: 48,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'No meter readings found',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
