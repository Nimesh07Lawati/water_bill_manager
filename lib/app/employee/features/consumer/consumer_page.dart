import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/household/house_hold_list_provider.dart';
import 'package:water_bill_manager/app/app_core/widgets/state_views.dart';
import 'package:water_bill_manager/app/employee/features/household/widgets/household_qr_panel.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart';
import 'package:url_launcher/url_launcher.dart';

class ConsumersPage extends ConsumerStatefulWidget {
  const ConsumersPage({super.key});

  @override
  ConsumerState<ConsumersPage> createState() => _ConsumersPageState();
}

class _ConsumersPageState extends ConsumerState<ConsumersPage> {
  final _scrollController = ScrollController();

  /// Current search text, lowercased once here rather than on every record
  /// in [_filter].
  String _query = '';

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

  /// Opens the household form in edit mode. A saved edit pops `true`, which
  /// is the signal to refetch — the list holds the pre-edit copy otherwise.
  Future<void> _editConsumer(HouseholdItem item) async {
    final saved = await context.push<bool>(
      AppRoutes.employeeAddHousehold,
      extra: item,
    );
    if (saved == true && mounted) {
      ref.read(householdListProvider.notifier).refresh();
    }
  }

  /// Deletes a consumer after confirmation, then reloads the list.
  ///
  /// Confirmation names the consumer rather than asking about "this item":
  /// the cards are visually alike, and the only thing distinguishing the one
  /// about to be removed is the name the reader thought they tapped.
  Future<void> _deleteConsumer(HouseholdItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete consumer?'),
        content: Text(
          '${item.consumerName} (${item.meterNumber}) will be removed. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final result = await ref
        .read(householdRepositoryProvider)
        .deleteHousehold(item.id);

    if (!mounted) return;

    result.fold(
      (failure) => SnackbarService.showTop(
        context,
        failure.message,
        icon: Icons.error_outline_rounded,
        backgroundColor: Colors.red.shade600,
      ),
      (_) {
        SnackbarService.showTop(
          context,
          '${item.consumerName} deleted',
          icon: Icons.check_circle_outline_rounded,
          backgroundColor: Colors.green.shade600,
        );
        // Refetch rather than removing the row locally: the list is paged,
        // so dropping one row locally would leave the page sizes and the
        // total count disagreeing with the server.
        ref.read(householdListProvider.notifier).refresh();
      },
    );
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

  /// Narrows the loaded page of households to those matching [_query].
  ///
  /// App-side only for now: this filters the records already fetched, not the
  /// whole register. The list pages as you scroll, so a consumer on a page
  /// that has not loaded yet will not appear — searching the full register
  /// needs a query parameter on the household endpoint.
  ///
  /// Every field the card can show is searchable, so staff can type whatever
  /// they happen to have: a name, the consumer ID off a bill, a meter number
  /// off the meter itself, a phone number, or a tole.
  List<HouseholdItem> _filter(List<HouseholdItem> items) {
    if (_query.isEmpty) return items;
    return items.where((item) {
      return item.consumerName.toLowerCase().contains(_query) ||
          item.consumerId.toLowerCase().contains(_query) ||
          item.meterNumber.toLowerCase().contains(_query) ||
          item.contactNumber.toLowerCase().contains(_query) ||
          item.email.toLowerCase().contains(_query) ||
          item.tole.toLowerCase().contains(_query) ||
          item.wardNumber.toString() == _query;
    }).toList();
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
            Padding(
              // Same insets as the chat list's search pill.
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: AppSearchField(
                hintText: ref.watch(stringsProvider).searchConsumers,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
              ),
            ),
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
                  final items = _filter(data.items);

                  if (items.isEmpty) {
                    final s = ref.watch(stringsProvider);
                    // Two different empty states: an empty register is a
                    // "nothing here yet" message, while an empty result set
                    // has to name the query, or it reads as the register
                    // having emptied itself.
                    final isSearching = _query.isNotEmpty;
                    // Its own RefreshIndicator: the page's one lives in the
                    // non-empty branch below, so without this a pull on an
                    // empty list would do nothing.
                    return RefreshIndicator(
                      onRefresh: () =>
                          ref.read(householdListProvider.notifier).refresh(),
                      child: AppEmptyView(
                        icon: Icons.person_search_rounded,
                        title: isSearching
                            ? s.noMatchesFor(_query)
                            : s.noConsumersFound,
                        message: isSearching
                            ? s.tryADifferentSearch
                            : s.consumersAppearOnceAdded,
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
                      itemCount: items.length + (data.isLoadingMore ? 1 : 0),

                      separatorBuilder: (_, _) => const SizedBox(height: 10),

                      itemBuilder: (context, index) {
                        if (index >= items.length) {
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

                        final item = items[index];

                        return _ConsumerCard(
                          item: item,
                          onShowOnMap: () => _showOnMap(item),
                          onOpenInGoogleMaps: () => _openInGoogleMaps(item),
                          onEdit: () => _editConsumer(item),
                          onDelete: () => _deleteConsumer(item),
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
    required this.onEdit,
    required this.onDelete,
  });

  final HouseholdItem item;
  final VoidCallback onShowOnMap;
  final VoidCallback onOpenInGoogleMaps;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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

                  // Record actions live behind the expand rather than in the
                  // header: the two map chips up there are what field staff
                  // tap all day, and a delete sitting beside them is one
                  // mis-tap from removing a consumer. Down here it takes a
                  // deliberate expand, and there is room for real labels
                  // instead of another bare icon.
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    color: theme.colorScheme.outline.withValues(alpha: 0.1),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: TextButton.icon(
                          onPressed: widget.onEdit,
                          icon: const Icon(Icons.edit_outlined, size: 17),
                          label: const Text('Edit'),
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TextButton.icon(
                          onPressed: widget.onDelete,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 17,
                          ),
                          label: const Text('Delete'),
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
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
            // Boxed to the glyph size so the branded image and the Material
            // icons below occupy the same square, keeping this chip the same
            // diameter as the in-app map chip beside it.
            child: SizedBox.square(dimension: 18, child: _glyph(color)),
          ),
        ),
      ),
    );
  }

  /// The branded variant draws Google's own mark, untinted: their brand
  /// guidelines do not allow recolouring it, so [color] reaches only the chip
  /// behind it and the Material fallbacks.
  ///
  /// A consumer with no coordinates keeps the struck-through Material icon
  /// rather than the logo — the logo would promise a destination the record
  /// cannot supply.
  Widget _glyph(Color color) {
    if (!hasLocation) {
      return Icon(Icons.location_off_rounded, size: 18, color: color);
    }
    if (!_isGoogle) {
      return Icon(Icons.location_on_rounded, size: 18, color: color);
    }
    return Image.asset(
      'assets/app_icons/google_maps.webp',
      width: 18,
      height: 18,
      // Before the brand asset is dropped into assets/app_icons/,
      // Image.asset would paint a debug error box in the card corner. The
      // directions glyph keeps the button legible either way.
      errorBuilder: (_, _, _) =>
          Icon(Icons.directions_rounded, size: 18, color: color),
    );
  }
}

// ── Empty state ───────────────────────────────────────────────────────────────

// ── Error state ───────────────────────────────────────────────────────────────
