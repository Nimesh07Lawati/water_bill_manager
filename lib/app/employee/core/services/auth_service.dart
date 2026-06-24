class AuthService {
  static const String _validEmail = 'user@gmail.com';
  static const String _validPassword = 'Admin@123';
  static const String _validEmailAdmin = 'admin@gmail.com';
  static const String _validPasswordAdmin = 'Admin@123';

  const AuthService();

  Future<bool> login({required String email, required String password}) async {
    await Future.delayed(const Duration(seconds: 2));
    return email.trim() == _validEmail && password == _validPassword;
  }

  Future<bool> loginAdmin({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    return email.trim() == _validEmailAdmin && password == _validPasswordAdmin;
  }
}
