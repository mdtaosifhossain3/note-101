import 'package:dio/dio.dart';

import '../error/app_failure.dart';

/// Translates transport-level errors into domain-friendly [AppFailure]s.
AppFailure mapErrorToFailure(Object error) {
  if (error is AppFailure) return error;
  if (error is! DioException) return UnexpectedFailure(error);

  return switch (error.type) {
    DioExceptionType.connectionError ||
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => const NetworkFailure(),
    DioExceptionType.badResponse => ServerFailure(
      statusCode: error.response?.statusCode,
    ),
    DioExceptionType.cancel ||
    DioExceptionType.badCertificate ||
    DioExceptionType.unknown => UnexpectedFailure(error),
  };
}
