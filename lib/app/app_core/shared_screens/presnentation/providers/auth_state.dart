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
  final AppUser user;
  const AuthAuthenticated(this.user);
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
}

/// Replaces the old JWT-based session (LoginResponse + JwtClaims).
/// Wraps the FirebaseAuth user plus the role fetched from Firestore,
/// since Firebase custom claims aren't used here (small user base).
class AppUser {
  final String uid;
  final String email;
  final String? displayName;
  final String
  role; // e.g. 'admin' or 'meterreader' — from Firestore `users/{uid}` doc

  const AppUser({
    required this.uid,
    required this.email,
    required this.role,
    this.displayName,
  });
}

// --- OLD JWT-based session model, kept for reference / future API restore ---
// class AuthAuthenticated extends AuthState {
//   final LoginResponse session;
//   const AuthAuthenticated(this.session);
// }
