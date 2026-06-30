import 'package:water_bill_manager/app/app_core/shared_screens/data/model/jwt_claims.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class LoginResponse {
  final String token;
  final String refreshToken;
  final JwtClaims claims;

  LoginResponse({
    required this.token,
    required this.refreshToken,
    required this.claims,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final token = json['token'];

    return LoginResponse(
      token: token,
      refreshToken: json['refreshToken'],
      claims: JwtClaims.fromJson(JwtDecoder.decode(token)),
    );
  }
}
