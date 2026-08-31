import 'package:dio/dio.dart';

sealed class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(super.message, {this.statusCode});
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure(super.message);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

class ValidationFailure extends Failure {
  final Map<String, dynamic>? errors;
  const ValidationFailure(super.message, {this.errors});
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}

/// Maps a DioException into a typed Failure.
Failure mapDioExceptionToFailure(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const TimeoutFailure('Connection timed out. Please try again.');

    case DioExceptionType.connectionError:
      return const NetworkFailure('No internet connection.');

    case DioExceptionType.badResponse:
      final statusCode = e.response?.statusCode;
      final data = e.response?.data;
      final message = _extractMessage(data) ?? 'Something went wrong.';

      if (statusCode == 401 || statusCode == 403) {
        return UnauthorizedFailure(message);
      }
      if (statusCode == 422 || statusCode == 400) {
        return ValidationFailure(
          message,
          errors: data is Map<String, dynamic> ? data['errors'] : null,
        );
      }
      return ServerFailure(message, statusCode: statusCode);

    case DioExceptionType.cancel:
      return const UnknownFailure('Request was cancelled.');

    case DioExceptionType.badCertificate:
      return const NetworkFailure('Security certificate error.');

    case DioExceptionType.unknown:
      return const NetworkFailure(
        'Unable to connect. Please check your internet.',
      );
    case DioExceptionType.transformTimeout:
      // TODO: Handle this case.
      throw UnimplementedError();
  }
}

String? _extractMessage(dynamic data) {
  if (data is Map<String, dynamic>) {
    return data['Message'] as String? ??
        data['message'] as String? ??
        data['error'] as String?;
  }
  return null;
}

// --- Firebase error mapping, kept for reference / future Firebase
// --- restore. Mirrored mapDioExceptionToFailure so repositories shared
// --- the same error-handling shape on either backend. ---
// /// Maps a FirebaseException (Firestore/Auth) into a typed Failure.
// /// Mirrors mapDioExceptionToFailure so repositories share the same
// /// error-handling shape whether they're calling the old REST API
// /// or the new Firestore backend.
// Failure mapFirebaseExceptionToFailure(FirebaseException e) {
//   switch (e.code) {
//     case 'permission-denied':
//       return UnauthorizedFailure(
//         e.message ?? 'You do not have permission to do this.',
//       );
//
//     case 'unavailable':
//     case 'deadline-exceeded':
//       return const TimeoutFailure('Connection timed out. Please try again.');
//
//     case 'unauthenticated':
//       return const UnauthorizedFailure('Please sign in again.');
//
//     case 'not-found':
//       return ServerFailure(e.message ?? 'Requested data was not found.');
//
//     case 'already-exists':
//       return ValidationFailure(e.message ?? 'This record already exists.');
//
//     case 'cancelled':
//       return const UnknownFailure('Request was cancelled.');
//
//     default:
//       return ServerFailure(
//         e.message ?? 'Something went wrong.',
//         statusCode: null,
//       );
//   }
// }
