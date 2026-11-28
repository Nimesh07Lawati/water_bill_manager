import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:water_bill_manager/app/app_core/network/api_constant.dart';
import 'package:water_bill_manager/app/app_core/utility/app_log.dart';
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

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (options.path == ApiConstants.login) {
          return handler.next(options);
        }

        final local = ref.read(authLocalDataSourceProvider);
        final token = await local.getToken();

        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final local = ref.read(authLocalDataSourceProvider);
          await local.clear();
          ref.read(authNotifierProvider.notifier).reset();
        }
        handler.next(error);
      },
    ),
  );

  if (kDebugMode) {
    dio.interceptors.add(_LoggingInterceptor());
  }

  return dio;
});

/// Logs one line per request and one per response, paired and timed.
///
/// Replaces Dio's `LogInterceptor`, which printed every header on its own
/// line and dumped full bodies both ways — so a single call filled a screen
/// and two concurrent calls interleaved into something unreadable.
///
/// Bodies are logged only when a call fails. That is the point at which the
/// payload is worth reading, and it keeps a healthy session to one compact
/// line per leg.
class _LoggingInterceptor extends Interceptor {
  /// Request start times, keyed on the options object Dio threads through to
  /// the matching response or error.
  static const _startedAtKey = 'appLogStartedAt';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startedAtKey] = DateTime.now();
    AppLog.request(options.method, options.path);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLog.response(
      response.statusCode,
      response.requestOptions.path,
      _elapsed(response.requestOptions),
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;

    AppLog.response(
      err.response?.statusCode,
      options.path,
      _elapsed(options),
      isError: true,
    );

    // The detail only appears on the failure path, where it is the thing
    // being debugged.
    AppLog.error('${err.type.name} · ${err.message ?? 'no message'}');
    if (options.data != null) {
      AppLog.warn('request body: ${_redact(options.data)}');
    }
    if (err.response?.data != null) {
      AppLog.warn('response body: ${err.response?.data}');
    }

    handler.next(err);
  }

  static Duration _elapsed(RequestOptions options) {
    final startedAt = options.extra[_startedAtKey];
    if (startedAt is! DateTime) return Duration.zero;
    return DateTime.now().difference(startedAt);
  }

  /// Keeps credentials out of the console. A failed login is one of the most
  /// likely things to be looked at here, and its body is the user's password.
  static Object? _redact(Object? data) {
    if (data is! Map) return data;
    const secrets = {'password', 'token', 'refreshToken', 'newPassword'};
    return {
      for (final entry in data.entries)
        entry.key: secrets.contains(entry.key) ? '***' : entry.value,
    };
  }
}
