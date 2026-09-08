// lib/app/app_core/features/chat/presentation/chat_providers.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_message.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_repository.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_thread.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_user.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(
    ref.watch(firestoreProvider),
    ref.watch(firebaseAuthProvider),
  ),
);

/// The signed-in user as a chat directory entry, or null when logged out.
final currentChatUserProvider = Provider<ChatUser?>((ref) {
  final authState = ref.watch(authNotifierProvider);
  return switch (authState) {
    AuthAuthenticated(:final session) => ChatUser.fromClaims(session.claims),
    _ => null,
  };
});

/// One row of the chat list: a person, plus the thread with them if one has
/// been started. [thread] is null until the first message is sent either way.
class ChatListEntry {
  const ChatListEntry({required this.user, this.thread});

  final ChatUser user;
  final ChatThread? thread;

  bool isUnreadFor(String myUserId) => thread?.isUnreadFor(myUserId) ?? false;

  DateTime? get lastMessageAt => thread?.lastMessageAt;
  String get lastMessage => thread?.lastMessage ?? '';
}

/// The people directory for this user's institution, live.
///
/// Kept as its own stream rather than folded into [chatContactsProvider]:
/// combining two Firestore streams with `asyncExpand` deadlocks, because
/// `asyncExpand` pauses its source until the inner stream *completes*, and a
/// snapshot stream never does. The source then never delivers another event —
/// which stranded this list on Firestore's initial empty from-cache snapshot
/// and made it look permanently empty. Riverpod combines them safely instead.
final chatDirectoryProvider = StreamProvider<List<ChatUser>>((ref) async* {
  final me = ref.watch(currentChatUserProvider);
  if (me == null) {
    yield const [];
    return;
  }

  final repo = ref.watch(chatRepositoryProvider);
  // Sign-in has to land before the listener attaches, or the first snapshot
  // comes back permission-denied.
  await repo.ensureSignedIn();
  yield* repo.watchContacts(institutionId: me.institutionId, myUserId: me.id);
});

/// Every thread this user takes part in, live, keyed by thread id.
final chatThreadsProvider = StreamProvider<Map<String, ChatThread>>((
  ref,
) async* {
  final me = ref.watch(currentChatUserProvider);
  if (me == null) {
    yield const {};
    return;
  }

  final repo = ref.watch(chatRepositoryProvider);
  await repo.ensureSignedIn();
  yield* repo.watchThreads(me.id);
});

/// The chat list: everyone this user can message, newest conversation first.
///
/// Who shows up follows the role: an admin sees the staff, and an employee
/// sees the staff plus the admins. (Dropping the admin-side role filter is
/// all it takes to let admins message each other.)
final chatContactsProvider = Provider<AsyncValue<List<ChatListEntry>>>((ref) {
  final me = ref.watch(currentChatUserProvider);
  if (me == null) return const AsyncValue.data([]);

  final directory = ref.watch(chatDirectoryProvider);

  // Threads only decorate the rows with a preview, so a slow or failed thread
  // query must not hide the people — fall back to "no conversations yet".
  final threads = ref.watch(chatThreadsProvider).value ?? const {};

  return directory.whenData((users) {
    final visible = me.isAdmin
        ? users.where((u) => !u.isAdmin).toList()
        : users;

    final entries = [
      for (final user in visible)
        ChatListEntry(
          user: user,
          thread: threads[ChatThread.idFor(me.id, user.id)],
        ),
    ];

    // Active conversations float to the top, most recent first; everyone else
    // keeps the alphabetical order the directory stream set.
    entries.sort((a, b) {
      final aAt = a.lastMessageAt;
      final bAt = b.lastMessageAt;
      if (aAt == null && bAt == null) return 0;
      if (aAt == null) return 1;
      if (bAt == null) return -1;
      return bAt.compareTo(aAt);
    });

    return entries;
  });
});

/// Live messages for one conversation, oldest first.
///
/// autoDispose matters here: providers are keep-alive by default in
/// Riverpod 3, so without it every conversation ever opened would hold its
/// Firestore listener — and keep billing reads — for the life of the app.
final chatMessagesProvider = StreamProvider.autoDispose
    .family<List<ChatMessage>, String>((ref, threadId) async* {
      final repo = ref.watch(chatRepositoryProvider);
      await repo.ensureSignedIn();
      yield* repo.watchMessages(threadId);
    });

/// Total unread conversations — drives the badge on the dashboard tile.
final unreadChatCountProvider = Provider<int>((ref) {
  final me = ref.watch(currentChatUserProvider);
  if (me == null) return 0;

  return ref
          .watch(chatContactsProvider)
          .value
          ?.where((e) => e.isUnreadFor(me.id))
          .length ??
      0;
});

/// Keeps the Firestore chat directory in step with the REST session.
///
/// Wired from the root widget rather than from `AuthNotifier` so the chat
/// feature depends on auth and not the other way round — the notifier lives
/// under `shared_screens`, which nothing feature-specific should reach into.
///
/// Registration is fire-and-forget: a Firestore hiccup must never be able to
/// fail a login that the REST API already accepted. The cost is that a user
/// whose registration failed is briefly missing from other people's contact
/// lists, and reappears on their next launch.
void listenChatPresence(WidgetRef ref) {
  ref.listen<AuthState>(authNotifierProvider, (previous, next) {
    final repo = ref.read(chatRepositoryProvider);

    if (next is AuthAuthenticated) {
      repo.registerUser(ChatUser.fromClaims(next.session.claims));
    } else if (previous is AuthAuthenticated) {
      repo.signOut();
    }
  });
}
