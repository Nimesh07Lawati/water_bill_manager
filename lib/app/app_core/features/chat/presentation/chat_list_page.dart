// lib/app/app_core/features/chat/presentation/chat_list_page.dart

import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_user.dart';
import 'package:water_bill_manager/app/app_core/features/chat/presentation/chat_providers.dart';
import 'package:water_bill_manager/app/app_core/features/chat/presentation/chat_roster_provider.dart';

/// The chat home — every colleague, newest conversation first, updating live
/// off Firestore.
///
/// Shared by both shells: an admin sees the staff, an employee sees the staff
/// plus the admins (see [chatContactsProvider]). People appear whether or not
/// there is any chat history with them; someone who is on the staff roster
/// but has never signed in appears muted and cannot be opened, because there
/// is no addressable chat id for them yet.
class ChatListPage extends ConsumerStatefulWidget {
  const ChatListPage({super.key});

  @override
  ConsumerState<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends ConsumerState<ChatListPage> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ChatListEntry> _filter(List<ChatListEntry> entries) {
    if (_query.isEmpty) return entries;
    final q = _query.toLowerCase();
    return entries
        .where(
          (e) =>
              e.user.name.toLowerCase().contains(q) ||
              e.user.email.toLowerCase().contains(q) ||
              e.lastMessage.toLowerCase().contains(q),
        )
        .toList();
  }

  /// Opens the conversation, unless this person has never signed in — their
  /// id is a staff-record id, not a chat id, so a thread addressed with it
  /// would be one the other side never looks at. Say so instead of opening a
  /// conversation whose messages would go nowhere.
  void _openConversation(ChatListEntry entry) {
    if (entry.isPending) {
      SnackbarService.showTop(
        context,
        '${entry.user.name} has not signed in to the app yet, so there is '
        'no conversation to open.',
        icon: Icons.schedule_rounded,
      );
      return;
    }
    context.push(AppRoutes.chatConversation, extra: entry.user);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final me = ref.watch(currentChatUserProvider);
    final entriesAsync = ref.watch(chatContactsProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Chat',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: Column(
        children: [
          _SearchField(
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
          ),
          Expanded(
            child: entriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => _ChatErrorState(
                message: error is Failure
                    ? error.message
                    : 'Chat is unavailable right now.',
                // Invalidating the combining Provider would not restart the
                // underlying Firestore listeners; the streams have to go.
                onRetry: () {
                  ref.invalidate(chatDirectoryProvider);
                  ref.invalidate(chatThreadsProvider);
                  ref.invalidate(chatStaffRosterProvider);
                },
              ),
              data: (entries) {
                final visible = _filter(entries);
                if (visible.isEmpty) {
                  return _ChatEmptyState(hasQuery: _query.isNotEmpty);
                }

                // The directory and threads are live streams, but the staff
                // roster is a one-shot REST call — so a colleague added while
                // the app is open needs this to show up.
                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(chatStaffRosterProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final entry = visible[index];
                      return _ChatContactTile(
                        entry: entry,
                        isUnread: me != null && entry.isUnreadFor(me.id),
                        onTap: () => _openConversation(entry),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Search ───────────────────────────────────────────────────────────────────

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search people and messages',
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          isDense: true,
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerLow,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.15),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: BorderSide(color: theme.colorScheme.primary),
          ),
        ),
      ),
    );
  }
}

// ── Row ──────────────────────────────────────────────────────────────────────

class _ChatContactTile extends StatelessWidget {
  const _ChatContactTile({
    required this.entry,
    required this.isUnread,
    required this.onTap,
  });

  final ChatListEntry entry;
  final bool isUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = entry.user;
    final lastAt = entry.lastMessageAt;
    final isPending = entry.isPending;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              // Muted rather than hidden: the roster should read as the whole
              // team, with the not-yet-joined clearly a step behind.
              Opacity(
                opacity: isPending ? 0.5 : 1,
                child: ChatAvatar(user: user, size: 50),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isPending
                                  ? theme.colorScheme.onSurfaceVariant
                                  : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _RoleBadge(user: user),
                      ],
                    ),
                    const SizedBox(height: 3),
                    if (isPending)
                      const _PendingSubtitle()
                    else
                      Text(
                        // No conversation yet → show who they are instead, so
                        // the row is never blank.
                        entry.lastMessage.isNotEmpty
                            ? entry.lastMessage
                            : user.email,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isUnread
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: isUnread
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (lastAt != null) ...[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatChatTime(lastAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: isUnread
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: isUnread
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 5),
                    if (isUnread)
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Why a roster row cannot be opened yet. Kept short enough for one line at
/// the row's width.
class _PendingSubtitle extends StatelessWidget {
  const _PendingSubtitle();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Row(
      children: [
        Icon(Icons.schedule_rounded, size: 13, color: color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            "Hasn't signed in yet",
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontStyle: FontStyle.italic,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.user});

  final ChatUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = user.isAdmin ? theme.colorScheme.primary : AppColors.success;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        user.roleLabel,
        style: theme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

// ── Avatar ───────────────────────────────────────────────────────────────────

/// The contact's photo, falling back to their initials. Shared with the
/// conversation screen's app bar.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({super.key, required this.user, this.size = 50});

  final ChatUser user;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final fallback = Center(
      child: Text(
        user.initials,
        style: theme.textTheme.titleMedium?.copyWith(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: user.photoUrl.isEmpty
          ? fallback
          : ClipOval(
              child: Image.network(
                user.photoUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }
}

// ── Time ─────────────────────────────────────────────────────────────────────

/// 12-hour clock for today's messages, `dd/MM` for anything older — the same
/// split every chat app uses. Hand-rolled because the app doesn't depend on
/// `intl` for AD dates.
String formatChatTime(DateTime time) {
  final now = DateTime.now();
  final isToday =
      time.year == now.year && time.month == now.month && time.day == now.day;

  if (!isToday) {
    return '${time.day.toString().padLeft(2, '0')}/'
        '${time.month.toString().padLeft(2, '0')}';
  }

  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${time.hour < 12 ? 'AM' : 'PM'}';
}

// ── Empty / error ────────────────────────────────────────────────────────────

class _ChatEmptyState extends StatelessWidget {
  const _ChatEmptyState({required this.hasQuery});

  final bool hasQuery;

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
                hasQuery ? Icons.search_off_rounded : Icons.forum_outlined,
                size: 40,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              hasQuery ? 'No matches' : 'No one to chat with yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              hasQuery
                  ? 'Try a different name or message'
                  // Both sources are empty at this point: nobody has signed
                  // in, and the staff roster came back empty or unavailable.
                  : 'Employees added by the committee appear here '
                        'automatically',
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

class _ChatErrorState extends StatelessWidget {
  const _ChatErrorState({required this.message, required this.onRetry});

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
