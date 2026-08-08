class AppValidators {
  AppValidators._();

  static final _emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');

  /// Returns an error message, or null if valid.
  static String? validateEmail(String value) {
    final email = value.trim();
    if (email.isEmpty) return 'Required';
    if (!_emailRegex.hasMatch(email)) return 'Enter a valid email';
    return null;
  }

  /// Returns an error message, or null if valid.
  static String? validatePassword(String value) {
    if (value.isEmpty) return 'Required';
    if (value.length < 6) return 'Minimum 6 characters';
    return null;
  }

  // returns an error message on number fields, or null if valid.
  static String? validateNumber(String value) {
    if (value.isEmpty) return 'Required';
    if (double.tryParse(value) == null) return 'Enter a valid number';
    return null;
  }
}
