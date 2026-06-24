class AuthService {
  static const String _validEmail = 'user@gmail.com';
  static const String _validPassword = 'Admin@123';
  static const String _validEmailAdmin = 'admin@gmail.com';
  static const String _validPasswordAdmin = 'Admin@123';

  const AuthService();

  /// Returns 'employee', 'admin', or null on failure
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    if (email.trim() == _validEmailAdmin && password == _validPasswordAdmin) {
      return 'admin';
    }
    if (email.trim() == _validEmail && password == _validPassword) {
      return 'employee';
    }
    return null;
  }
}
