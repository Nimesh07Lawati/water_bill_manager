// lib/app/app_core/features/chat/presentation/chat_roster_provider.dart

import 'package:flutter/foundation.dart';
import 'package:water_bill_manager/app/app_core/utility/app_log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_list_entry.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_thread.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_user.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/data_source/staff_repo.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart';

/// One page big enough to hold a committee's whole team. The chat list has no
/// scroll pagination of its own and `filterStaff` is the only listing
/// endpoint, so the roster is pulled in a single call — raise this (or page
/// through) if a committee ever grows past it.
const _rosterPageSize = 200;

/// The committee's staff roster, straight from the REST API.
///
/// This is the list of people who *exist*; `chatDirectoryProvider` is the list
/// of people who have *signed in*. The chat list needs both — see
/// [mergeChatRoster].
///
/// Layering note: this reaches into a `comitee/` feature from `app_core/`.
/// The staff endpoint is the only roster the app has, and both shells already
/// call `staffRepositoryProvider` (`add_meter_reading.dart`,
/// `qr_scanner_page.dart`), so it is reachable under either role.
final chatStaffRosterProvider = FutureProvider<List<StaffModel>>((ref) async {
  final repo = ref.watch(staffRepositoryProvider);
  final result = await repo.getStaffList(
    pageIndex: 1,
    pageSize: _rosterPageSize,
  );
  return result.fold((failure) => throw failure, (data) => data.items);
});

/// Builds the chat list by folding the staff roster into the Firestore
/// directory, so a colleague shows up whether or not they have ever signed in
/// and whether or not there is a conversation with them yet.
///
/// Who shows up follows the role: an admin sees the staff, and an employee
/// sees the staff plus the admins. (Dropping the admin-side role filter is all
/// it takes to let admins message each other.)
///
/// Each roster record is matched to a directory entry by id first, then by
/// email. A match means that person has signed in, so the directory's id — the
/// JWT `sub`, the only id both ends of a conversation agree on — is used and
/// the row is fully messageable. No match means they have never signed in, and
/// the row is marked [ChatListEntry.isPending]: visible, but not messageable,
/// because a `StaffModel.id` cannot address a thread (see
/// `docs/chat-firebase-setup.md`).
List<ChatListEntry> mergeChatRoster({
  required ChatUser me,
  required List<ChatUser> directory,
  required List<StaffModel> roster,
  required Map<String, ChatThread> threads,
}) {
  final visible = me.isAdmin
      ? directory.where((u) => !u.isAdmin).toList()
      : directory;

  final byId = {for (final u in visible) u.id: u};
  final byEmail = <String, ChatUser>{};
  for (final u in visible) {
    final key = _emailKey(u.email);
    if (key.isNotEmpty) byEmail[key] = u;
  }

  // Roster records that turned out to be someone already in the directory,
  // keyed by that directory id, so their API photo can fill a blank avatar.
  final rosterByDirectoryId = <String, StaffModel>{};
  final pending = <StaffModel>[];
  var matchedById = 0;
  var matchedByEmail = 0;

  for (final staff in roster) {
    // The directory stream drops nameless entries; keep the two consistent.
    if (staff.fullName.trim().isEmpty) continue;
    // Never offer a chat with yourself.
    if (staff.id == me.id || _sameEmail(staff.email, me.email)) continue;

    final match = byId[staff.id] ?? byEmail[_emailKey(staff.email)];
    if (match != null) {
      if (byId.containsKey(staff.id)) {
        matchedById++;
      } else {
        matchedByEmail++;
      }
      rosterByDirectoryId[match.id] = staff;
    } else {
      pending.add(staff);
    }
  }

  _logIdSpaceVerdict(
    rosterSize: roster.length,
    matchedById: matchedById,
    matchedByEmail: matchedByEmail,
    pending: pending.length,
  );

  final entries = <ChatListEntry>[
    for (final user in visible)
      ChatListEntry(
        // A directory entry with no photo of its own borrows the staff
        // record's, so avatars stop being initials once HR uploads one.
        user: _withRosterPhoto(user, rosterByDirectoryId[user.id]),
        thread: threads[ChatThread.idFor(me.id, user.id)],
      ),
    for (final staff in pending)
      ChatListEntry(user: _pendingChatUser(staff, me), isPending: true),
  ];

  // Active conversations first (most recent first), then everyone else who can
  // be messaged, then the not-yet-signed-in tail — alphabetical within each
  // band. The comparator is total on purpose: `List.sort` is not stable in
  // Dart, so leaning on the directory's incoming order would shuffle rows.
  entries.sort((a, b) {
    final byBand = _band(a).compareTo(_band(b));
    if (byBand != 0) return byBand;

    final aAt = a.lastMessageAt;
    final bAt = b.lastMessageAt;
    if (aAt != null && bAt != null) {
      final byRecency = bAt.compareTo(aAt);
      if (byRecency != 0) return byRecency;
    }

    return a.user.name.toLowerCase().compareTo(b.user.name.toLowerCase());
  });

  return entries;
}

/// Sort band: 0 = has a conversation, 1 = messageable, 2 = never signed in.
int _band(ChatListEntry e) {
  if (e.isPending) return 2;
  return e.lastMessageAt != null ? 0 : 1;
}

String _emailKey(String email) => email.trim().toLowerCase();

bool _sameEmail(String a, String b) {
  final keyA = _emailKey(a);
  return keyA.isNotEmpty && keyA == _emailKey(b);
}

ChatUser _withRosterPhoto(ChatUser user, StaffModel? staff) {
  if (staff == null || user.photoUrl.isNotEmpty || staff.imgUrl.isEmpty) {
    return user;
  }
  return ChatUser(
    id: user.id,
    name: user.name,
    email: user.email,
    role: user.role,
    institutionId: user.institutionId,
    photoUrl: staff.imgUrl,
  );
}

/// A display-only [ChatUser] for someone who is on the roster but has no
/// directory entry. The id is a `StaffModel.id` and is *not* addressable —
/// only [ChatListEntry.isPending] rows carry one, and those never open a
/// conversation.
ChatUser _pendingChatUser(StaffModel staff, ChatUser me) => ChatUser(
  id: staff.id,
  name: staff.fullName,
  // Role is left blank rather than guessed; `roleLabel` renders it as
  // 'Staff', which is what every roster record is.
  role: '',
  email: staff.email,
  institutionId: me.institutionId,
  photoUrl: staff.imgUrl,
);

/// Answers, from real data, the open question in `docs/chat-firebase-setup.md`:
/// is `StaffModel.id` the same id space as the JWT `sub`?
///
/// Every roster record for a colleague who has signed in can be matched two
/// ways — by id or by email — and which one hits tells us the answer. Once the
/// verdict is settled this (and the email fallback) can go, and pending rows
/// can become messageable if the ids do line up.
void _logIdSpaceVerdict({
  required int rosterSize,
  required int matchedById,
  required int matchedByEmail,
  required int pending,
}) {
  if (!kDebugMode) return;

  final String verdict;
  if (matchedById > 0 && matchedByEmail == 0) {
    verdict =
        'staff-list ids ARE the chat id space (JWT sub) — pending rows '
        'could safely be made messageable';
  } else if (matchedById == 0 && matchedByEmail > 0) {
    verdict =
        'staff-list ids are a DIFFERENT id space from the JWT sub — '
        'pending rows must stay display-only';
  } else if (matchedById == 0 && matchedByEmail == 0) {
    verdict =
        'inconclusive — no roster member has signed in yet, so there is '
        'nothing to compare against';
  } else {
    verdict =
        'inconsistent — some records match by id and some only by email; '
        'treat the ids as unreliable';
  }

  AppLog.info(
    'chat roster $rosterSize · matched by id $matchedById · '
    'by email $matchedByEmail · pending $pending → $verdict',
  );
}
