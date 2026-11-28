import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/house_hold_list_provider.dart';
import 'package:water_bill_manager/app/app_core/widgets/state_views.dart';
import 'package:water_bill_manager/app/employee/features/household/widgets/household_qr_panel.dart';
import 'package:url_launcher/url_launcher.dart';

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
  /// Opens the house in Google Maps (or whatever handles a maps URL),
  /// rather than the in-app map. Field staff navigating to a meter want
  /// turn-by-turn, which the in-app view cannot give them.
  Future<void> _openInGoogleMaps(HouseholdItem item) async {
    final location = item.location;
    if (location == null) {
      SnackbarService.showTop(
        context,
        ref.read(stringsProvider).noLocationFor(item.consumerName),
        icon: Icons.location_off_rounded,
      );
      return;
    }

    // The universal maps URL rather than a `geo:` URI: it opens the Google
    // Maps app when installed and falls back to the browser when not, so
    // the tap never dead-ends.
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1'
      '&query=${location.latitude},${location.longitude}',
    );

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      SnackbarService.showTop(
        context,
        'Could not open Google Maps.',
        icon: Icons.error_outline_rounded,
      );
    }
  }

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

                error: (error, _) => AppErrorView(
                  retryLabel: ref.watch(stringsProvider).retry,
                  message: error.toString(),
                  onRetry: () =>
                      ref.read(householdListProvider.notifier).refresh(),
                ),

                data: (data) {
                  if (data.items.isEmpty) {
                    final s = ref.watch(stringsProvider);
                    // Its own RefreshIndicator: the page's one lives in the
                    // non-empty branch below, so without this a pull on an
                    // empty list would do nothing.
                    return RefreshIndicator(
                      onRefresh: () =>
                          ref.read(householdListProvider.notifier).refresh(),
                      child: AppEmptyView(
                        icon: Icons.person_search_rounded,
                        title: s.noConsumersFound,
                        message: s.consumersAppearOnceAdded,
                      ),
                    );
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
                          onOpenInGoogleMaps: () => _openInGoogleMaps(item),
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
  const _ConsumerCard({
    required this.item,
    required this.onShowOnMap,
    required this.onOpenInGoogleMaps,
  });

  final HouseholdItem item;
  final VoidCallback onShowOnMap;
  final VoidCallback onOpenInGoogleMaps;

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
                    const SizedBox(width: 6),
                    _MapButton.google(
                      hasLocation: item.hasLocation,
                      onTap: widget.onOpenInGoogleMaps,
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

                // The household's QR, so a reader can pull it up — or
                // reshare it — without going through the committee app.
                if (_isExpanded) ...[
                  const SizedBox(height: 14),
                  HouseholdQrPanel(consumer: item),
                ],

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
  const _MapButton({required this.hasLocation, required this.onTap})
    : _isGoogle = false;

  /// Hands the coordinates to Google Maps instead of the in-app view.
  const _MapButton.google({required this.hasLocation, required this.onTap})
    : _isGoogle = true;

  final bool hasLocation;
  final VoidCallback onTap;
  final bool _isGoogle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final s = ref.watch(stringsProvider);
    final color = hasLocation
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    return Tooltip(
      message: hasLocation
          ? (_isGoogle ? 'Open in Google Maps' : s.showOnMap)
          : s.noLocationSaved,
      child: Material(
        color: color.withValues(alpha: 0.1),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              !hasLocation
                  ? Icons.location_off_rounded
                  : _isGoogle
                  ? Icons.open_in_new_rounded
                  : Icons.location_on_rounded,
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

// ── Error state ───────────────────────────────────────────────────────────────
