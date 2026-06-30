import 'package:dio/dio.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/login_request_model.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/login_response_model.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponse> login(LoginRequest request);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<LoginResponse> login(LoginRequest request) async {
    final response = await dio.post(ApiConstants.login, data: request.toJson());

    return LoginResponse.fromJson(response.data);
  }
}
