import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:water_bill_manager/app/app_core/network/dio_client.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/data_source/auth_local_data_source.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/data_source/login_remote_data_source.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/repo/login_repo.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_notifier.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(ref.watch(dioProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});

final secureStorageProvider = Provider((ref) => const FlutterSecureStorage());

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSource(ref.watch(secureStorageProvider));
});

final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

// --- Firebase providers, kept for reference / future Firebase restore ---
// final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
//   return FirebaseAuth.instance;
// });
//
// final firestoreProvider = Provider<FirebaseFirestore>((ref) {
//   return FirebaseFirestore.instance;
// });
//
// final googleSignInProvider = Provider<GoogleSignIn>((ref) {
//   return GoogleSignIn.instance;
// });
