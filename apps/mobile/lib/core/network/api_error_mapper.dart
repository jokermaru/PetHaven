import 'package:dio/dio.dart';
import '../errors/failures.dart';

Failure mapDioException(DioException error) {
  final statusCode = error.response?.statusCode;

  if (statusCode == 401) return const AuthFailure();

  if (error.type == DioExceptionType.connectionError ||
      (error.type == DioExceptionType.unknown && error.response == null)) {
    return NetworkFailure(
      'Could not reach the server. Check your connection and API URL '
      '(${error.requestOptions.baseUrl}).',
    );
  }

  final data = error.response?.data;
  if (data is Map) {
    final errors = data['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final firstField = errors.values.first;
      if (firstField is List && firstField.isNotEmpty) {
        final fieldMessage = firstField.first;
        if (fieldMessage is String && fieldMessage.isNotEmpty) {
          return ServerFailure(fieldMessage, statusCode: statusCode);
        }
      }
    }
  }

  final message =
      (data as Map?)?['message'] as String? ??
      error.message ??
      'Unexpected error';

  return ServerFailure(message, statusCode: statusCode);
}
