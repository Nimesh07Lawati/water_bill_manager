import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // Auth-token interceptor disabled — auth now goes through Firebase Auth,
  // not the old JWT/local-storage flow. Re-enable if the REST API comes
  // back and still expects a Bearer token on requests.
  //
  // dio.interceptors.add(
  //   InterceptorsWrapper(
  //     onRequest: (options, handler) async {
  //       if (options.path == ApiConstants.login) {
  //         return handler.next(options);
  //       }
  //
  //       final local = ref.read(authLocalDataSourceProvider);
  //       final token = await local.getToken();
  //
  //       if (token != null) {
  //         options.headers['Authorization'] = 'Bearer $token';
  //       }
  //
  //       handler.next(options);
  //     },
  //     onError: (error, handler) async {
  //       if (error.response?.statusCode == 401) {
  //         final local = ref.read(authLocalDataSourceProvider);
  //         await local.clear();
  //         ref.read(authNotifierProvider.notifier).reset();
  //       }
  //       handler.next(error);
  //     },
  //   ),
  // );

  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        error: true,
        logPrint: (object) => debugPrint(object.toString()),
      ),
    );
  }

  return dio;
});
