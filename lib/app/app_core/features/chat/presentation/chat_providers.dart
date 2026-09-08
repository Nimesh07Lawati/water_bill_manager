// lib/app/app_core/features/chat/presentation/chat_providers.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_contact.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_message.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/presentation/providers/staff_list_provider.dart';

/// Who the signed-in user can message.
///
/// Both roles get the staff list; an employee additionally gets the committee
/// admin pinned to the top, since staff report upward. The signed-in user is
/// dropped from their own list — a staff member shouldn't see a thread with
/// themselves.
///
/// Derived from [staffListProvider], so pull-to-refresh and infinite scroll
/// on the chat list drive that notifier directly.
final chatContactsProvider = Provider<AsyncValue<List<ChatContact>>>((ref) {
  final authState = ref.watch(authNotifierProvider);
  final claims = switch (authState) {
    AuthAuthenticated(:final session) => session.claims,
    _ => null,
  };
  final isAdmin = claims?.role == 'khaneypaniadmin';
  final myEmail = claims?.email.trim().toLowerCase() ?? '';

  return ref.watch(staffListProvider).whenData((state) {
    final contacts = <ChatContact>[
      if (!isAdmin) ChatContact.committeeAdmin,
      for (final staff in state.items)
        // The staff id and the JWT's `sub` don't always line up, so match on
        // email too before deciding a row is the user themselves.
        if (staff.id != claims?.userId &&
            !(myEmail.isNotEmpty &&
                staff.email.trim().toLowerCase() == myEmail))
          ChatContact.fromStaff(staff),
    ];
    return contacts;
  });
});

/// In-memory message threads, keyed by [ChatContact.id].
///
/// TODO(api): there is no messaging endpoint in ApiConstants yet, so nothing
/// here is sent, delivered or persisted — threads reset when the app is
/// killed. Swap this notifier for a repository-backed one (and give the send
/// button a real failure path) once the backend exposes chat.
final chatStoreProvider =
    NotifierProvider<ChatStoreNotifier, Map<String, List<ChatMessage>>>(
      ChatStoreNotifier.new,
    );

class ChatStoreNotifier extends Notifier<Map<String, List<ChatMessage>>> {
  @override
  Map<String, List<ChatMessage>> build() => const {};

  List<ChatMessage> threadFor(String contactId) => state[contactId] ?? const [];

  void send(String contactId, String text) {
    final body = text.trim();
    if (body.isEmpty) return;

    final message = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      text: body,
      sentAt: DateTime.now(),
      isMine: true,
    );

    state = {
      ...state,
      contactId: [...threadFor(contactId), message],
    };
  }
}

/// The newest message in a thread, or null while it's empty — what the chat
/// list shows under each name in place of the employee code.
ChatMessage? latestMessage(
  Map<String, List<ChatMessage>> store,
  String contactId,
) {
  final thread = store[contactId];
  return (thread == null || thread.isEmpty) ? null : thread.last;
}
