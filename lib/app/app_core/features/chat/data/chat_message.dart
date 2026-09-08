// lib/app/app_core/features/chat/data/chat_message.dart

/// A single message in a one-to-one thread.
///
/// Messages currently live only in memory (see `chatStoreProvider`) — the
/// backend has no messaging endpoint yet, so nothing is persisted or
/// delivered. The shape mirrors what a `KhaneyPaniChat` API would return so
/// the UI doesn't have to change when one lands.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.text,
    required this.sentAt,
    required this.isMine,
  });

  final String id;
  final String text;
  final DateTime sentAt;

  /// True when the signed-in user sent it — drives the bubble alignment.
  final bool isMine;
}
