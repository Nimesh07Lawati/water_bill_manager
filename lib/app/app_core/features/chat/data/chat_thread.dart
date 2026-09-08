// lib/app/app_core/features/chat/data/chat_thread.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// The summary half of a conversation — one `chatThreads/{threadId}` doc.
///
/// Denormalised so the chat list can render previews and unread state from a
/// single query, rather than opening a messages subcollection per row.
class ChatThread {
  const ChatThread({
    required this.id,
    required this.participants,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.lastMessageSenderId,
    required this.readAt,
  });

  final String id;

  /// Exactly two app user ids, sorted — see [ChatThread.idFor].
  final List<String> participants;

  final String lastMessage;
  final DateTime? lastMessageAt;
  final String lastMessageSenderId;

  /// Per-participant "last opened the thread" stamps, keyed by user id.
  final Map<String, DateTime> readAt;

  /// Deterministic thread id for a pair of users: both ends sort the two ids
  /// and join them, so each side addresses the same document without a
  /// lookup or a "find or create" round trip.
  static String idFor(String a, String b) {
    final pair = [a, b]..sort();
    return '${pair.first}__${pair.last}';
  }

  /// True when the other person has said something since this user last
  /// opened the thread.
  bool isUnreadFor(String userId) {
    if (lastMessageAt == null) return false;
    if (lastMessageSenderId == userId) return false;
    final seen = readAt[userId];
    return seen == null || lastMessageAt!.isAfter(seen);
  }

  /// The other participant's id, or null on a malformed doc.
  String? otherParticipant(String myUserId) =>
      participants.where((p) => p != myUserId).firstOrNull;

  factory ChatThread.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final rawReadAt = data['readAt'] as Map<String, dynamic>? ?? const {};

    return ChatThread(
      id: doc.id,
      participants: (data['participants'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      lastMessage: data['lastMessage'] as String? ?? '',
      lastMessageAt: (data['lastMessageAt'] as Timestamp?)?.toDate(),
      lastMessageSenderId: data['lastMessageSenderId'] as String? ?? '',
      readAt: {
        for (final entry in rawReadAt.entries)
          if (entry.value is Timestamp)
            entry.key: (entry.value as Timestamp).toDate(),
      },
    );
  }
}
