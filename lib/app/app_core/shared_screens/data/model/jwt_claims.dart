class JwtClaims {
  final String userId;
  final String name;
  final String email;
  final String institutionId;
  final String schoolId;
  final String role;
  final int expiry;

  JwtClaims({
    required this.userId,
    required this.name,
    required this.email,
    required this.institutionId,
    required this.schoolId,
    required this.role,
    required this.expiry,
  });

  factory JwtClaims.fromJson(Map<String, dynamic> json) {
    return JwtClaims(
      userId: json['sub'],
      name: json['http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name'],
      email: json['email'],
      institutionId: json['InstitutionId'],
      schoolId: json['SchoolId'],
      role:
          json['http://schemas.microsoft.com/ws/2008/06/identity/claims/role'],
      expiry: json['exp'],
    );
  }
}
