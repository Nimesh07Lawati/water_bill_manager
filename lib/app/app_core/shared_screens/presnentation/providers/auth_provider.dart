import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/dio_client.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/data_source/login_remote_data_source.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/data/repo/login_repo.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(ref.watch(dioProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});
