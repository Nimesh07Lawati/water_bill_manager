import 'package:water_bill_manager/app/app_core/shared_screens/data/data_source/login_remote_data_source.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/login_request_model.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/model/login_response_model.dart';

abstract class AuthRepository {
  Future<LoginResponse> login(LoginRequest request);
}

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<LoginResponse> login(LoginRequest request) {
    return remoteDataSource.login(request);
  }
}
