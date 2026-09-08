// lib/app/app_core/features/chat/data/chat_repository.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_message.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_thread.dart';
import 'package:water_bill_manager/app/app_core/features/chat/data/chat_user.dart';
import 'package:water_bill_manager/app/app_core/network/failure.dart';

/// Firestore-backed real-time chat.
///
/// Layout:
///   chatUsers/{appUserId}                        — the directory
///   chatThreads/{threadId}                       — one per pair, summary
///   chatThreads/{threadId}/messages/{messageId}  — the messages
///
/// `threadId` is derived from the two app user ids (see [ChatThread.idFor]),
/// so both participants address the same document without a lookup.
class ChatRepository {
  ChatRepository(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  static const _usersCollection = 'chatUsers';
  static const _threadsCollection = 'chatThreads';
  static const _messagesCollection = 'messages';

  /// Longest message the security rules will accept — kept in sync with
  /// firestore.rules so a rejected write can't surprise the user.
  static const maxMessageLength = 2000;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection(_usersCollection);

  CollectionReference<Map<String, dynamic>> get _threads =>
      _firestore.collection(_threadsCollection);

  /// Firestore rules are evaluated against a Firebase identity, and this app
  /// signs in against the REST API instead — so there is no Firebase user
  /// until one is created here.
  ///
  /// Anonymous sign-in is the bridge: it makes `request.auth != null` true,
  /// which is enough for the rules to reject the unauthenticated internet.
  /// It is NOT enough to prove *which* app user is calling, because the
  /// anonymous uid has no relation to the JWT's `sub`.
  ///
  /// TODO(backend): expose an endpoint that mints a Firebase custom token
  /// (Admin SDK, `createCustomToken(aspNetUserId)`), then swap this for
  /// `signInWithCustomToken` — `request.auth.uid` becomes the real user id
  /// and the participant-scoped rules already written in firestore.rules can
  /// be switched on. Until then any signed-in client can read any thread.
  Future<void> ensureSignedIn() async {
    if (_auth.currentUser != null) return;
    await _auth.signInAnonymously();
  }

  /// Drops the Firebase identity when the REST session ends, so the next
  /// user on a shared device doesn't inherit the previous one's listeners.
  ///
  /// The anonymous account itself is left behind rather than deleted —
  /// deletion needs a recent sign-in and can fail — so enable Firebase Auth's
  /// automatic clean-up of unused anonymous accounts on the project.
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // Never block logout on Firebase.
    }
  }

  /// Publishes (or refreshes) this user's directory entry. Called on every
  /// login and session restore so name/role changes propagate.
  Future<Either<Failure, Unit>> registerUser(ChatUser user) async {
    if (user.id.isEmpty) {
      return const Left(
        UnknownFailure('Cannot register a user without an id.'),
      );
    }
    try {
      await ensureSignedIn();
      await _users.doc(user.id).set(user.toDoc(), SetOptions(merge: true));
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return const Left(UnknownFailure('Could not join chat.'));
    }
  }

  /// Everyone in [institutionId] except [myUserId].
  ///
  /// Scoped to the institution so separate committees never see each other;
  /// accounts whose JWT has no InstitutionId share [kDefaultInstitution].
  Stream<List<ChatUser>> watchContacts({
    required String institutionId,
    required String myUserId,
  }) {
    return _users
        .where('institutionId', isEqualTo: institutionId)
        .snapshots()
        .map(
          (snap) =>
              snap.docs
                  .map(ChatUser.fromDoc)
                  .where((u) => u.id != myUserId && u.name.isNotEmpty)
                  .toList()
                ..sort(
                  (a, b) =>
                      a.name.toLowerCase().compareTo(b.name.toLowerCase()),
                ),
        );
  }

  /// Every thread this user takes part in, keyed by thread id for an easy
  /// join against the contact list.
  Stream<Map<String, ChatThread>> watchThreads(String myUserId) {
    return _threads
        .where('participants', arrayContains: myUserId)
        .snapshots()
        .map(
          (snap) => {
            for (final doc in snap.docs) doc.id: ChatThread.fromDoc(doc),
          },
        );
  }

  /// The messages of one thread, oldest first.
  Stream<List<ChatMessage>> watchMessages(String threadId) {
    return _threads
        .doc(threadId)
        .collection(_messagesCollection)
        .orderBy('sentAt')
        .snapshots()
        .map((snap) => snap.docs.map(ChatMessage.fromDoc).toList());
  }

  /// Writes the message and updates the thread summary in one batch, so the
  /// chat list preview can never drift from the thread's actual last message.
  ///
  /// The thread doc is created on first send (`merge: true`), which is why
  /// there's no separate "start conversation" call.
  Future<Either<Failure, Unit>> sendMessage({
    required ChatUser from,
    required ChatUser to,
    required String text,
  }) async {
    final body = text.trim();
    if (body.isEmpty) return const Right(unit);
    if (body.length > maxMessageLength) {
      return const Left(ValidationFailure('Message is too long to send.'));
    }

    try {
      await ensureSignedIn();

      final threadId = ChatThread.idFor(from.id, to.id);
      final threadRef = _threads.doc(threadId);
      final messageRef = threadRef.collection(_messagesCollection).doc();

      // Ordering runs off the client clock rather than a server timestamp.
      // A serverTimestamp() reads back as null in the local (pre-ack)
      // snapshot, so an optimistic message would sort to the wrong end of
      // the list and visibly jump once the server acknowledged it. The
      // server value is written alongside as the trustworthy record; the
      // cost is that badly skewed device clocks can interleave messages
      // oddly, which is an acceptable trade for a committee-sized app.
      final now = Timestamp.now();

      final batch = _firestore.batch()
        ..set(messageRef, {
          'text': body,
          'senderId': from.id,
          'sentAt': now,
          'serverSentAt': FieldValue.serverTimestamp(),
        })
        ..set(threadRef, {
          'participants': [from.id, to.id]..sort(),
          'institutionId': from.institutionId,
          'lastMessage': body,
          'lastMessageAt': now,
          'lastMessageSenderId': from.id,
          // The sender has by definition seen their own message; stamping it
          // here keeps the row out of their own unread state.
          'readAt': {from.id: now},
        }, SetOptions(merge: true));

      await batch.commit();
      return const Right(unit);
    } on FirebaseException catch (e) {
      return Left(_mapFirebaseException(e));
    } catch (_) {
      return const Left(UnknownFailure('Message could not be sent.'));
    }
  }

  /// Stamps "user opened this thread", clearing the unread dot.
  ///
  /// Best-effort: a thread with no messages yet has no document to merge
  /// into, and a failure here should never block reading.
  Future<void> markRead({
    required String threadId,
    required String myUserId,
  }) async {
    try {
      await ensureSignedIn();
      await _threads.doc(threadId).set({
        'readAt': {myUserId: Timestamp.now()},
      }, SetOptions(merge: true));
    } catch (_) {
      // Ignored on purpose — see doc comment.
    }
  }

  Failure _mapFirebaseException(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return const UnauthorizedFailure(
          'You do not have access to this conversation.',
        );
      case 'unavailable':
      case 'network-request-failed':
        return const NetworkFailure(
          'No connection. Messages will send once you are back online.',
        );
      default:
        return UnknownFailure(e.message ?? 'Chat is unavailable right now.');
    }
  }
}
