class JwtClaims {
  final String userId;
  final String name;
  final String email;
  final String? institutionId;
  final String? schoolId;
  final String role;
  final int expiry;

  JwtClaims({
    required this.userId,
    required this.name,
    required this.email,
    this.institutionId,
    this.schoolId,
    required this.role,
    required this.expiry,
  });

  factory JwtClaims.fromJson(Map<String, dynamic> json) {
    return JwtClaims(
      userId: json['sub'] as String? ?? '',
      name:
          json['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name']
              as String? ??
          '',
      email: json['email'] as String? ?? '',
      institutionId: json['InstitutionId'] as String?,
      schoolId: json['SchoolId'] as String?,
      role: _parseRole(json),
      expiry: json['exp'] is int
          ? json['exp'] as int
          : int.tryParse(json['exp']?.toString() ?? '') ?? 0,
    );
  }

  /// ASP.NET's JWT serializer emits the role claim as a single string
  /// when the user has exactly one role, but as a JSON array when they
  /// have more than one — same claim key, different shape. Handle both.
  static String _parseRole(Map<String, dynamic> json) {
    const roleKey =
        'http://schemas.microsoft.com/ws/2008/06/identity/claims/role';
    final raw = json[roleKey];
    if (raw is List && raw.isNotEmpty) return raw.first.toString();
    return raw?.toString() ?? '';
  }
}
