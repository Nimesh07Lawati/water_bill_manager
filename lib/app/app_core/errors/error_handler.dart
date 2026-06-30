import 'package:dio/dio.dart';

import 'exceptions.dart';

class ErrorHandler {
  static Exception handle(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutException();

      case DioExceptionType.connectionError:
        return const NetworkException();

      case DioExceptionType.badResponse:
        switch (e.response?.statusCode) {
          case 400:
            return BadRequestException(
              e.response?.data['message'] ?? 'Bad Request',
            );

          case 401:
            return UnauthorizedException(
              e.response?.data['message'] ?? 'Unauthorized',
            );

          case 404:
            return const NotFoundException();

          case 500:
            return const ServerException();

          default:
            return UnknownException(
              e.response?.data['message'] ?? 'Unknown error',
            );
        }

      default:
        return UnknownException(e.message ?? 'Unknown error');
    }
  }
}
