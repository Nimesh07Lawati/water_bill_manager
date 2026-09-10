// lib/app/app_core/features/chat/data/chat_user.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/jwt_claims.dart';

/// The role string the REST API puts on the JWT for a committee admin.
/// Matched as a literal everywhere else in the app; named here because the
/// chat directory has to persist and re-read it.
const String kAdminRole = 'khaneypaniadmin';

/// Institution bucket for accounts whose JWT carries no `InstitutionId`.
/// Without a fallback those users would land in a bucket of their own and
/// see an empty contact list.
const String kDefaultInstitution = 'default';

/// One person in the chat directory (`chatUsers/{id}`).
///
/// This collection — not the staff API — is the source of truth for who can
/// be messaged. Each user writes their own entry on login (see
/// `ChatRepository.registerUser`), which is what makes a stable, shared id
/// available on both ends of a conversation: `StaffModel.id` and the JWT's
/// `sub` don't reliably line up, so thread ids built from staff-list ids
/// would never match the ones the other side computed.
///
/// Consequence worth knowing: someone who has never signed in has no entry
/// and so can't be messaged. The chat list still *shows* them, by folding the
/// staff roster in alongside this directory — see `mergeChatRoster` — but
/// those rows are display-only for exactly the id reason above.
class ChatUser {
  const ChatUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.institutionId,
    this.photoUrl = '',
  });

  /// The app's own user id — the JWT `sub`. Also the document id.
  final String id;

  final String name;
  final String email;
  final String role;
  final String institutionId;
  final String photoUrl;

  bool get isAdmin => role == kAdminRole;

  /// Badge text on the chat row.
  String get roleLabel => isAdmin ? 'Admin' : 'Staff';

  factory ChatUser.fromClaims(JwtClaims claims) => ChatUser(
    id: claims.userId,
    name: claims.name,
    email: claims.email,
    role: claims.role,
    institutionId: claims.institutionId ?? kDefaultInstitution,
  );

  factory ChatUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return ChatUser(
      id: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? '',
      institutionId: data['institutionId'] as String? ?? kDefaultInstitution,
      photoUrl: data['photoUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toDoc() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'institutionId': institutionId,
    'photoUrl': photoUrl,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  /// Up to two initials for the placeholder avatar, e.g. 'Ram Thapa' → 'RT'.
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
