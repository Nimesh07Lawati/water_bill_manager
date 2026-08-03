import 'package:dio/dio.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/jwt_claims.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/login_request_model.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/login_response_model.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';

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

      state = AuthAuthenticated(response);
    } on DioException catch (e) {
      state = AuthError(
        e.response?.statusCode == 401
            ? 'Invalid email or password'
            : 'Something went wrong. Please try again.',
      );
    } catch (_) {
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
        // TODO: try refreshToken-based renewal here instead of clearing,
        // once a refresh endpoint exists.
        await local.clear();
        state = const AuthInitial();
        return;
      }

      state = AuthAuthenticated(
        LoginResponse(
          token: token,
          refreshToken: refreshToken,
          claims: JwtClaims.fromJson(JwtDecoder.decode(token)),
        ),
      );
    } catch (_) {
      // Corrupted storage, malformed token, unexpected claim shape —
      // fail safe to logged-out rather than leaving the splash hanging.
      state = const AuthInitial();
    }
  }

  void reset() => state = const AuthInitial();
}
