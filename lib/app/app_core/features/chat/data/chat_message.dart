// lib/app/app_core/features/chat/data/chat_message.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// A single message, stored at `chatThreads/{threadId}/messages/{id}`.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.sentAt,
    this.isPending = false,
  });

  final String id;
  final String text;
  final String senderId;
  final DateTime sentAt;

  /// True while the write is still only in the local cache — drives the
  /// clock glyph on the bubble.
  final bool isPending;

  bool isMine(String myUserId) => senderId == myUserId;

  factory ChatMessage.fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return ChatMessage(
      id: doc.id,
      text: data['text'] as String? ?? '',
      senderId: data['senderId'] as String? ?? '',
      // Ordering and display both run off the client clock — see
      // ChatRepository.sendMessage for why the server timestamp can't do
      // this job. Falls back to the server value if an older document
      // predates the client field.
      sentAt:
          (data['sentAt'] as Timestamp?)?.toDate() ??
          (data['serverSentAt'] as Timestamp?)?.toDate() ??
          DateTime.now(),
      isPending: doc.metadata.hasPendingWrites,
    );
  }
}
