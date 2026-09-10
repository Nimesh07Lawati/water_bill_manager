// lib/app/app_core/features/chat/data/chat_list_entry.dart

import 'package:water_bill_manager/app/app_core/features/chat/data/chat_thread.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_user.dart';

/// One row of the chat list: a person, plus the thread with them if one has
/// been started. [thread] is null until the first message is sent either way.
class ChatListEntry {
  const ChatListEntry({
    required this.user,
    this.thread,
    this.isPending = false,
  });

  final ChatUser user;
  final ChatThread? thread;

  /// True when this person came from the staff roster (the REST API) and has
  /// no `chatUsers` entry, because they have never signed in to the app.
  ///
  /// Their [user] id is a `StaffModel.id`, which is *not* an addressable chat
  /// id — see `mergeChatRoster`. The row is still shown so the roster reads
  /// as the whole team, but it must never open a conversation: a message
  /// written against that id lands in a thread document the other person's
  /// client never computes, and is silently lost.
  final bool isPending;

  bool isUnreadFor(String myUserId) => thread?.isUnreadFor(myUserId) ?? false;

  DateTime? get lastMessageAt => thread?.lastMessageAt;
  String get lastMessage => thread?.lastMessage ?? '';
}
