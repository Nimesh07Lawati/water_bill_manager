# Firebase chat — setup notes

Real-time 1:1 chat between committee admins and meter readers, backed by
Firestore. Everything else in this app still talks to the ASP.NET REST API;
Firebase is used **only** for chat.

Firebase project: `water-bill-manager-dev`

---

## The one thing to understand first

Login goes through the ASP.NET API and returns a JWT. Firestore security
rules can only see a *Firebase* identity. These are two unrelated identity
systems, and bridging them is what most of the design below is about.

Two consequences that drove everything:

1. The app signs in to Firebase **anonymously** purely so
   `request.auth != null` is true. That anonymous uid has no link to the app
   user, so rules cannot verify *who* is calling.
2. `StaffModel.id` (staff list API) and the JWT's `sub` do not reliably
   match. Thread ids built from staff-list ids would differ on each side and
   the two people would write into different documents. Hence the
   `chatUsers` directory: every user publishes their own entry on login, and
   that id is the single shared id space.

---

## The chat list is roster + directory

`chatUsers` only has people who have **signed in**. The staff API has everyone
the committee has **created**. The chat list needs both, so
`mergeChatRoster` (`chat/presentation/chat_roster_provider.dart`) folds them
together:

- roster record matches a directory entry (by id, else by email) → the
  directory's id is used and the row is fully messageable;
- no match → the person has never signed in, and the row is marked
  `ChatListEntry.isPending`: shown muted with "Hasn't signed in yet", and
  tapping it explains rather than opening a conversation.

Pending rows have to stay display-only *because* of point 2 above. Their id is
a `StaffModel.id`, and a message written against it would land in a thread
document the other person's client never computes — silently lost.

### Open question: are the two id spaces actually the same?

Point 2 is the reason for all of the above, and it is worth confirming, since
`addStaff` posts a username/password/rolesId and so plausibly creates the
Identity user whose id the staff list then returns.

`mergeChatRoster` instruments the answer. Every roster record for someone who
*has* signed in can be matched two ways — by id or by email — and which one
hits is the verdict. In debug builds it prints one line per rebuild:

```
[chat] roster 7 · matched by id 5 · by email 0 · pending 2 → <verdict>
```

Read it with an admin signed in and at least one employee who has logged in at
least once:

- **matched by id > 0, by email 0** → same id space. Pending rows can be made
  messageable (drop `isPending`, and the email fallback with it).
- **matched by id 0, by email > 0** → different id spaces. Pending rows must
  stay display-only until the backend returns the Identity user id on the
  staff response.
- **both 0** → inconclusive; nobody on the roster has signed in yet.

---

## Setup sequence

### 1. Packages and native config
Already present in this repo before chat existed:

- `pubspec.yaml`: `firebase_core`, `cloud_firestore`, `firebase_auth`
- `lib/firebase_options.dart`, `android/app/google-services.json`,
  `ios/Runner/GoogleService-Info.plist`
- `com.google.gms.google-services` plugin in `android/settings.gradle.kts`
  and `android/app/build.gradle.kts`

If starting fresh: `flutterfire configure` generates all of the above.

### 2. Initialise Firebase
`lib/main.dart`:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### 3. Enable Anonymous sign-in
Firebase Console → Authentication → Sign-in method → **Anonymous** → enable.

Without this, `signInAnonymously()` throws `operation-not-allowed` and the
chat list shows its error state.

### 4. Deploy security rules
`firestore.rules` is in the repo root and referenced from `firebase.json`.

```
firebase deploy --only firestore:rules --project water-bill-manager-dev
```

Order matters: **deploy the rules before enabling Anonymous**, not after.
See the security note below.

### 5. Publish users into the directory on login
`listenChatPresence(ref)` is called from `MyApp.build` in `lib/main.dart`.
It listens to `authNotifierProvider` and writes `chatUsers/{appUserId}` on
every login and session restore, and signs out of Firebase on logout.

It is wired from the root widget, not from `AuthNotifier`, so the chat
feature depends on auth and not the reverse.

---

## Data model

```
chatUsers/{appUserId}
    id, name, email, role, institutionId, photoUrl, updatedAt

chatThreads/{threadId}
    participants[2] (sorted), institutionId,
    lastMessage, lastMessageAt, lastMessageSenderId,
    readAt: { userId: Timestamp }

chatThreads/{threadId}/messages/{messageId}
    text, senderId, sentAt (client), serverSentAt (server)
```

`threadId` = the two app user ids **sorted and joined with `__`**
(`ChatThread.idFor`). Deterministic, so both sides address the same document
with no lookup and no "find or create" round trip.

Contacts are scoped by `institutionId`, so separate committees never see
each other. Users with no `InstitutionId` on the JWT fall into
`kDefaultInstitution`.

Who appears in whose list: an admin sees staff; an employee sees staff plus
admins. That is a one-line role filter in `chatContactsProvider`.

---

## Key files

| Path | Role |
| --- | --- |
| `firestore.rules` | Security rules. Target participant-scoped rules are in there, commented, under `WITH CUSTOM TOKENS:` |
| `firestore.rules.previous` | Rollback snapshot of the old open rules. **Do not deploy.** |
| `chat/data/chat_repository.dart` | All Firestore reads/writes, `ensureSignedIn` |
| `chat/data/chat_user.dart` | Directory entry, `fromClaims` |
| `chat/data/chat_thread.dart` | Thread summary, `idFor`, unread logic |
| `chat/presentation/chat_providers.dart` | Streams + `listenChatPresence` |
| `chat/presentation/chat_list_page.dart` | Contact list |
| `chat/presentation/chat_conversation_page.dart` | Message thread |

Routes: `AppRoutes.chat` (`/chat`), `AppRoutes.chatConversation`
(`/chat/conversation`, contact passed via `extra`). Both are root-level so
the thread opens full-screen over either shell.

---

## Gotchas that cost real time

**Anonymous auth turns `allow if request.auth != null` into "allow
everyone."** The Firebase API key ships inside the APK and is trivially
extractable; anyone can mint an anonymous token and hit the Firestore REST
API. A blanket rule that looks safe while nothing signs in to Firebase
becomes wide open the moment Anonymous is enabled.

**Riverpod 3 does not auto-dispose by default** (`isAutoDispose = false`).
A `StreamProvider.family` for messages would hold a live Firestore listener
for every conversation ever opened, for the app's lifetime. Hence
`StreamProvider.autoDispose.family` on `chatMessagesProvider`.

**Never combine two Firestore streams with `asyncExpand`.** It pauses its
source until the inner stream *completes*, and a snapshot stream never
completes — so the source is paused forever after its first event. Firestore
emits an initial empty snapshot from cache before the server replies, so the
list got stranded on that empty one and looked permanently broken. Fix: two
independent `StreamProvider`s combined in a plain `Provider`.

**`FieldValue.serverTimestamp()` reads back as null in the local snapshot**
before the server acknowledges. Ordering by it makes optimistic messages
jump. Messages therefore order by a client `Timestamp.now()`, with
`serverSentAt` written alongside as the trustworthy record. Trade-off: badly
skewed device clocks can interleave messages.

**The directory only fills as people log in.** Someone who has never signed
in has no `chatUsers` entry and cannot be messaged — there'd be no way to
address them. Testing needs two accounts, each logged in at least once.

**Hot reload is not enough** after changing provider structure. Full restart.

---

## Still outstanding

**Per-user authorization.** Any signed-in client can currently read any
conversation. The fix is a Cloud Function that verifies the ASP.NET JWT
(it can simply call an existing authenticated endpoint with the token) and
returns `createCustomToken(aspNetUserId)`. Then swap `signInAnonymously()`
for `signInWithCustomToken()` in `ChatRepository.ensureSignedIn` and switch
on the commented rules. Requires the Blaze plan; no ASP.NET changes.

**App Check.** Cheaper interim step — attests requests come from the genuine
app binary, killing the extract-the-key attack. No backend, no Blaze.

**Anonymous account cleanup.** Logout signs out but does not delete the
anonymous account. Enable Firebase Auth's automatic cleanup of unused
anonymous accounts.
