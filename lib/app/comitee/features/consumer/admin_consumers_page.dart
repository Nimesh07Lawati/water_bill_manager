import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';
import 'package:water_bill_manager/app/app_core/widgets/form_app_bar.dart';
import 'package:water_bill_manager/app/employee/core/services/share_services.dart';
import 'package:water_bill_manager/app/employee/features/home/data/house_hold_model.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart';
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
      builder: (_) => _ConsumerDetailSheet(consumer: consumer),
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
                _row(
                  theme,
                  'Location',
                  'Ward ${item.wardNumber}, ${item.tole}',
                ),
                _row(theme, 'Contact', item.contactNumber),
                _row(theme, 'Meter', item.meterNumber),
                _row(theme, 'Registered', item.registrationDate, isLast: true),
              ],
            ),
          ],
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
              padding: const EdgeInsets.all(20),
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

            const SizedBox(height: 16),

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

class _ConsumerDetailSheet extends StatefulWidget {
  const _ConsumerDetailSheet({required this.consumer});

  final HouseholdItem consumer;

  @override
  State<_ConsumerDetailSheet> createState() => _ConsumerDetailSheetState();
}

class _ConsumerDetailSheetState extends State<_ConsumerDetailSheet> {
  /// Anchors the RepaintBoundary that ShareService captures to a PNG.
  final GlobalKey _qrCardKey = GlobalKey();

  bool _isSharing = false;

  Future<void> _shareQr() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    final c = widget.consumer;
    try {
      await ShareService.shareQrImage(
        qrCardKey: _qrCardKey,
        caption:
            '${c.consumerName} — Meter ${c.meterNumber}\n'
            'Scan this code in the Khaneypani app to record a meter reading.',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not share the QR code.')),
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = widget.consumer;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      // viewInsets alone is the keyboard; the system navigation bar lives in
      // padding.bottom, and without it the Share button sat underneath the
      // device's own bar. padding.bottom is already viewPadding minus
      // viewInsets, so the two never double up.
      padding: EdgeInsets.only(
        bottom:
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            28,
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

                  // ── Household QR ────────────────────────────────────
                  // The server generates and hosts one QR per household
                  // and hands back its path as `qrCode`; this just
                  // downloads and displays that image, so the sticker on
                  // the meter always matches what the backend issued.
                  _HouseholdQrPanel(
                    consumer: c,
                    cardKey: _qrCardKey,
                    isSharing: _isSharing,
                    onShare: _shareQr,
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
// Household QR Panel
// ─────────────────────────────────────────────────────────────────────────────

/// Renders the household's QR code plus the labelling a meter reader needs
/// to match a printed sticker to the right meter.
///
/// The code shown is the server-issued image at [HouseholdItem.qrCode], not
/// one generated on the device: the backend is what issues these, and
/// drawing a second code here would put two divergent generations of
/// sticker on the meters.
///
/// The card is wrapped in a RepaintBoundary so [ShareService.shareQrImage]
/// can capture it — the shared PNG therefore carries the consumer name and
/// meter number alongside the code, not a bare unlabelled square.
class _HouseholdQrPanel extends ConsumerWidget {
  const _HouseholdQrPanel({
    required this.consumer,
    required this.cardKey,
    required this.isSharing,
    required this.onShare,
  });

  final HouseholdItem consumer;
  final GlobalKey cardKey;
  final bool isSharing;
  final VoidCallback onShare;

  /// Rendered edge of the QR itself, and of the loading/error box that
  /// stands in for it — so the card does not resize as it loads.
  static const double _qrSize = 180;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    if (consumer.qrCode.trim().isEmpty) {
      return const _QrNotice(
        'No QR code — the server has not issued one for this household yet.',
      );
    }

    final qrAsync = ref.watch(householdQrImageProvider(consumer.qrCode));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Household QR',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),

        Center(
          child: RepaintBoundary(
            key: cardKey,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                // Solid white regardless of theme: the capture is printed,
                // and a dark-mode card would render an unscannable sticker.
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: _qrSize,
                    height: _qrSize,
                    child: qrAsync.when(
                      data: (bytes) => Image.memory(
                        bytes,
                        width: _qrSize,
                        height: _qrSize,
                        fit: BoxFit.contain,
                        gaplessPlayback: true,
                        // Bytes that are not a decodable image would
                        // otherwise throw during paint.
                        errorBuilder: (_, _, _) =>
                            const _QrPlaceholder.failed(),
                      ),
                      loading: () => const _QrPlaceholder.loading(),
                      error: (_, _) => const _QrPlaceholder.failed(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    consumer.consumerName,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Meter ${consumer.meterNumber}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),

        if (qrAsync.hasError) ...[
          const SizedBox(height: 8),
          Text(
            'Could not load the QR code. ${_failureMessage(qrAsync.error)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: qrAsync.hasError
              ? OutlinedButton.icon(
                  onPressed: () =>
                      ref.invalidate(householdQrImageProvider(consumer.qrCode)),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Retry'),
                )
              : OutlinedButton.icon(
                  // Sharing captures the card as it is painted, so it stays
                  // disabled until the image is actually on screen —
                  // otherwise the PNG would carry a spinner.
                  onPressed: (isSharing || !qrAsync.hasValue) ? null : onShare,
                  icon: isSharing
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.share_rounded, size: 18),
                  label: Text(isSharing ? 'Preparing…' : 'Share QR'),
                ),
        ),
      ],
    );
  }

  /// Unwraps the typed [Failure] thrown by the provider; falls back to the
  /// raw string for anything else.
  static String _failureMessage(Object? error) {
    if (error is Failure) return error.message;
    return error?.toString() ?? '';
  }
}

/// Stand-in painted inside the white QR card while the image loads or when
/// it cannot be fetched. Colours are fixed rather than themed because the
/// card behind it is always white.
class _QrPlaceholder extends StatelessWidget {
  const _QrPlaceholder.loading() : _isLoading = true;
  const _QrPlaceholder.failed() : _isLoading = false;

  final bool _isLoading;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: _isLoading
          ? const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.qr_code_2_rounded, size: 40, color: Colors.black26),
                SizedBox(height: 6),
                Text(
                  'QR unavailable',
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
    );
  }
}

/// Framed message used where the QR panel would go when there is no code to
/// show at all.
class _QrNotice extends StatelessWidget {
  const _QrNotice(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Text(
        message,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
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
