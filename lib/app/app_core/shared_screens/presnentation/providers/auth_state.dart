import 'package:water_bill_manager/app/app_core/shared_screens/data/model/login_response_model.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final LoginResponse session;
  const AuthAuthenticated(this.session);
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

// --- Firebase-based session model, kept for reference / future Firebase
// --- restore. Wrapped the FirebaseAuth user plus the role fetched from
// --- Firestore, since Firebase custom claims weren't used here. ---
// class AuthAuthenticated extends AuthState {
//   final AppUser user;
//   const AuthAuthenticated(this.user);
// }
//
// class AppUser {
//   final String uid;
//   final String email;
//   final String? displayName;
//   final String role; // from Firestore `users/{uid}` doc
//
//   const AppUser({
//     required this.uid,
//     required this.email,
//     required this.role,
//     this.displayName,
//   });
// }
