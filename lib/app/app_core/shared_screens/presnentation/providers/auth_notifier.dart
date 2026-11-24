import 'package:dio/dio.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/jwt_claims.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/login_request_model.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/login_response_model.dart';
import 'package:water_bill_manager/app/app_core/extension/page_route_extension.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/app_core/utility/app_log.dart';

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthInitial();

  Future<void> login({required String email, required String password}) async {
    state = const AuthLoading();
    try {
      final repository = ref.read(authRepositoryProvider);
      final response = await repository.login(
        LoginRequest(email: email, password: password),
      );

      await ref
          .read(authLocalDataSourceProvider)
          .saveSession(
            token: response.token,
            refreshToken: response.refreshToken,
          );

      AppLog.auth('signed in · role=${response.claims.role}');
      state = AuthAuthenticated(response);
    } on DioException catch (e) {
      final rejected = e.response?.statusCode == 401;
      AppLog.warn(
        rejected ? 'sign-in rejected (401)' : 'sign-in failed · ${e.type.name}',
      );
      state = AuthError(
        rejected
            ? 'Invalid email or password'
            : 'Something went wrong. Please try again.',
      );
    } catch (error, stack) {
      AppLog.error('sign-in threw', error, stack);
      state = const AuthError('Something went wrong. Please try again.');
    }
  }

  /// Called on app start to check for an existing, still-valid session.
  Future<void> restoreSession() async {
    try {
      final local = ref.read(authLocalDataSourceProvider);
      final token = await local.getToken();
      final refreshToken = await local.getRefreshToken();

      if (token == null || refreshToken == null) {
        state = const AuthInitial();
        return;
      }

      if (JwtDecoder.isExpired(token)) {
        AppLog.auth('stored token expired · signed out');
        await local.clear();
        state = const AuthInitial();
        return;
      }

      AppLog.auth('session restored');
      state = AuthAuthenticated(
        LoginResponse(
          token: token,
          refreshToken: refreshToken,
          claims: JwtClaims.fromJson(JwtDecoder.decode(token)),
        ),
      );
    } catch (_) {
      // Corrupted/undecodable token — fail safe to logged-out rather
      // than leaving the splash hanging.
      state = const AuthInitial();
    }
  }

  /// Self-registration is not part of the REST API — accounts are
  /// provisioned by an admin through KhaneyPaniStaff/AddStaff. The sign-up
  /// screen is kept (and reachable by route) but has no backend to call,
  /// so this reports that rather than silently doing nothing.
  Future<void> registerWithEmailPassword({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
    state = const AuthError(
      'Sign-up is unavailable. Ask an administrator to create your account.',
    );
  }

  Future<void> logout() async {
    AppLog.auth('signed out');
    await ref.read(authLocalDataSourceProvider).clear();
    state = const AuthInitial();
  }

  void reset() => state = const AuthInitial();
}

// --- Firebase Auth notifier logic, kept for reference / future Firebase
// --- restore. Paired with the commented providers in auth_provider.dart
// --- and the AppUser model in auth_state.dart. ---
// Future<void> loginWithEmailPassword({
//   required String email,
//   required String password,
// }) async {
//   state = const AuthLoading();
//   try {
//     final auth = ref.read(firebaseAuthProvider);
//     final credential = await auth.signInWithEmailAndPassword(
//       email: email,
//       password: password,
//     );
//     await _loadUserAndSetState(credential.user);
//   } on FirebaseAuthException catch (e) {
//     state = AuthError(_mapFirebaseError(e));
//   } catch (_) {
//     state = const AuthError('Something went wrong. Please try again.');
//   }
// }
//
// Future<void> loginWithGoogle() async {
//   state = const AuthLoading();
//   try {
//     final googleSignIn = ref.read(googleSignInProvider);
//     final googleUser = await googleSignIn.authenticate();
//
//     final googleAuth = googleUser.authentication;
//     final credential = GoogleAuthProvider.credential(
//       idToken: googleAuth.idToken,
//     );
//
//     final auth = ref.read(firebaseAuthProvider);
//     final userCredential = await auth.signInWithCredential(credential);
//
//     // Since only 4-5 known users should have access, reject anyone
//     // whose email isn't already registered in Firestore `users`.
//     final firestore = ref.read(firestoreProvider);
//     final doc = await firestore
//         .collection('users')
//         .doc(userCredential.user!.uid)
//         .get();
//
//     if (!doc.exists) {
//       await auth.signOut();
//       state = const AuthError(
//         'This Google account is not authorized for this app.',
//       );
//       return;
//     }
//
//     await _loadUserAndSetState(userCredential.user);
//   } on FirebaseAuthException catch (e) {
//     state = AuthError(_mapFirebaseError(e));
//   } catch (_) {
//     state = const AuthError('Something went wrong. Please try again.');
//   }
// }
//
// /// FirebaseAuth persists sessions itself, so no manual token storage.
// Future<void> restoreSession() async {
//   try {
//     final auth = ref.read(firebaseAuthProvider);
//     final user = auth.currentUser;
//
//     if (user == null) {
//       state = const AuthInitial();
//       return;
//     }
//
//     await _loadUserAndSetState(user);
//   } catch (_) {
//     state = const AuthInitial();
//   }
// }
//
// Future<void> registerWithEmailPassword({
//   required String email,
//   required String password,
//   required String fullName,
//   required String role,
// }) async {
//   state = const AuthLoading();
//   try {
//     final auth = ref.read(firebaseAuthProvider);
//     final credential = await auth.createUserWithEmailAndPassword(
//       email: email,
//       password: password,
//     );
//
//     final firebaseUser = credential.user;
//     if (firebaseUser == null) {
//       state = const AuthError('Something went wrong. Please try again.');
//       return;
//     }
//
//     await firebaseUser.updateDisplayName(fullName);
//
//     final firestore = ref.read(firestoreProvider);
//     await firestore.collection('users').doc(firebaseUser.uid).set({
//       'email': email,
//       'displayName': fullName,
//       'role': role,
//       'createdAt': FieldValue.serverTimestamp(),
//     });
//
//     state = AuthAuthenticated(
//       AppUser(
//         uid: firebaseUser.uid,
//         email: firebaseUser.email ?? email,
//         displayName: fullName,
//         role: role,
//       ),
//     );
//   } on FirebaseAuthException catch (e) {
//     state = AuthError(_mapRegisterError(e));
//   } catch (_) {
//     state = const AuthError('Something went wrong. Please try again.');
//   }
// }
//
// Future<void> logout() async {
//   final auth = ref.read(firebaseAuthProvider);
//   final googleSignIn = ref.read(googleSignInProvider);
//   await googleSignIn.signOut();
//   await auth.signOut();
//   state = const AuthInitial();
// }
//
// Future<void> _loadUserAndSetState(User? firebaseUser) async {
//   if (firebaseUser == null) {
//     state = const AuthInitial();
//     return;
//   }
//
//   final firestore = ref.read(firestoreProvider);
//   final doc = await firestore.collection('users').doc(firebaseUser.uid).get();
//
//   if (!doc.exists) {
//     state = const AuthError('User profile not found. Contact admin.');
//     return;
//   }
//
//   final role = doc.data()?['role'] as String? ?? 'meteruser';
//
//   state = AuthAuthenticated(
//     AppUser(
//       uid: firebaseUser.uid,
//       email: firebaseUser.email ?? '',
//       displayName: firebaseUser.displayName,
//       role: role,
//     ),
//   );
// }
//
// String _mapFirebaseError(FirebaseAuthException e) {
//   switch (e.code) {
//     case 'user-not-found':
//     case 'wrong-password':
//     case 'invalid-credential':
//       return 'Invalid email or password';
//     case 'user-disabled':
//       return 'This account has been disabled.';
//     default:
//       return 'Something went wrong. Please try again.';
//   }
// }
//
// String _mapRegisterError(FirebaseAuthException e) {
//   switch (e.code) {
//     case 'email-already-in-use':
//       return 'An account already exists with this email.';
//     case 'invalid-email':
//       return 'Please enter a valid email address.';
//     case 'weak-password':
//       return 'Password is too weak. Use at least 6 characters.';
//     default:
//       return 'Something went wrong. Please try again.';
//   }
// }
