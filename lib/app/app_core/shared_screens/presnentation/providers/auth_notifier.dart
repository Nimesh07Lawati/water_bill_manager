import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:water_bill_manager/app/app_core/extension/page_route_extension.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthInitial();

  Future<void> loginWithEmailPassword({
    required String email,
    required String password,
  }) async {
    state = const AuthLoading();
    try {
      final auth = ref.read(firebaseAuthProvider);
      final credential = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _loadUserAndSetState(credential.user);
    } on FirebaseAuthException catch (e) {
      state = AuthError(_mapFirebaseError(e));
    } catch (_) {
      state = const AuthError('Something went wrong. Please try again.');
    }
  }

  Future<void> loginWithGoogle() async {
    state = const AuthLoading();
    try {
      final googleSignIn = ref.read(googleSignInProvider);
      final googleUser = await googleSignIn.authenticate();

      final googleAuth = googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final auth = ref.read(firebaseAuthProvider);
      final userCredential = await auth.signInWithCredential(credential);

      // Since only 4-5 known users should have access, reject anyone
      // whose email isn't already registered in Firestore `users`.
      final firestore = ref.read(firestoreProvider);
      final doc = await firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!doc.exists) {
        await auth.signOut();
        state = const AuthError(
          'This Google account is not authorized for this app.',
        );
        return;
      }

      await _loadUserAndSetState(userCredential.user);
    } on FirebaseAuthException catch (e) {
      state = AuthError(_mapFirebaseError(e));
    } catch (_) {
      state = const AuthError('Something went wrong. Please try again.');
    }
  }

  /// Called on app start to check for an existing, still-valid session.
  /// FirebaseAuth persists sessions itself, so no manual token storage needed.
  Future<void> restoreSession() async {
    try {
      final auth = ref.read(firebaseAuthProvider);
      final user = auth.currentUser;

      if (user == null) {
        state = const AuthInitial();
        return;
      }

      await _loadUserAndSetState(user);
    } catch (_) {
      // Corrupted state, missing Firestore doc, etc. —
      // fail safe to logged-out rather than leaving the splash hanging.
      state = const AuthInitial();
    }
  }

  Future<void> registerWithEmailPassword({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    state = const AuthLoading();
    try {
      final auth = ref.read(firebaseAuthProvider);
      final credential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        state = const AuthError('Something went wrong. Please try again.');
        return;
      }

      await firebaseUser.updateDisplayName(fullName);

      // Same shape _loadUserAndSetState expects, so login afterwards
      // resolves to the correct role without any extra handling.
      final firestore = ref.read(firestoreProvider);
      await firestore.collection('users').doc(firebaseUser.uid).set({
        'email': email,
        'displayName': fullName,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      });

      state = AuthAuthenticated(
        AppUser(
          uid: firebaseUser.uid,
          email: firebaseUser.email ?? email,
          displayName: fullName,
          role: role,
        ),
      );
    } on FirebaseAuthException catch (e) {
      state = AuthError(_mapRegisterError(e));
    } catch (_) {
      state = const AuthError('Something went wrong. Please try again.');
    }
  }

  String _mapRegisterError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }

  Future<void> logout() async {
    final auth = ref.read(firebaseAuthProvider);
    final googleSignIn = ref.read(googleSignInProvider);
    await googleSignIn.signOut();
    await auth.signOut();
    state = const AuthInitial();
  }

  void reset() => state = const AuthInitial();

  Future<void> _loadUserAndSetState(User? firebaseUser) async {
    if (firebaseUser == null) {
      state = const AuthInitial();
      return;
    }

    final firestore = ref.read(firestoreProvider);
    final doc = await firestore.collection('users').doc(firebaseUser.uid).get();

    if (!doc.exists) {
      state = const AuthError('User profile not found. Contact admin.');
      return;
    }

    final role = doc.data()?['role'] as String? ?? 'meteruser';

    state = AuthAuthenticated(
      AppUser(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        displayName: firebaseUser.displayName,
        role: role,
      ),
    );
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password';
      case 'user-disabled':
        return 'This account has been disabled.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}

// --- OLD Dio/JWT-based notifier logic, kept for reference / future API restore ---
// Future<void> login({required String email, required String password}) async {
//   state = const AuthLoading();
//   try {
//     final repository = ref.read(authRepositoryProvider);
//     final response = await repository.login(
//       LoginRequest(email: email, password: password),
//     );
//     await ref
//         .read(authLocalDataSourceProvider)
//         .saveSession(
//           token: response.token,
//           refreshToken: response.refreshToken,
//         );
//     state = AuthAuthenticated(response);
//   } on DioException catch (e) {
//     state = AuthError(
//       e.response?.statusCode == 401
//           ? 'Invalid email or password'
//           : 'Something went wrong. Please try again.',
//     );
//   } catch (_) {
//     state = const AuthError('Something went wrong. Please try again.');
//   }
// }
//
// Future<void> restoreSession() async {
//   try {
//     final local = ref.read(authLocalDataSourceProvider);
//     final token = await local.getToken();
//     final refreshToken = await local.getRefreshToken();
//     if (token == null || refreshToken == null) {
//       state = const AuthInitial();
//       return;
//     }
//     if (JwtDecoder.isExpired(token)) {
//       await local.clear();
//       state = const AuthInitial();
//       return;
//     }
//     state = AuthAuthenticated(
//       LoginResponse(
//         token: token,
//         refreshToken: refreshToken,
//         claims: JwtClaims.fromJson(JwtDecoder.decode(token)),
//       ),
//     );
//   } catch (_) {
//     state = const AuthInitial();
//   }
// }
