import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({required this.message, this.statusCode, this.errors});

  final String message;
  final int? statusCode;
  final Map<String, List<String>>? errors;

  factory ApiException.fromDio(DioException exception) {
    final data = exception.response?.data;
    final body = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};
    final rawErrors = body['errors'];

    return ApiException(
      message:
          body['detail'] as String? ??
          body['message'] as String? ??
          exception.message ??
          'Something went wrong.',
      statusCode: exception.response?.statusCode,
      errors: rawErrors is Map<String, dynamic>
          ? rawErrors.map(
              (key, value) => MapEntry(
                key,
                (value as List<dynamic>)
                    .map((item) => item.toString())
                    .toList(),
              ),
            )
          : null,
    );
  }

  @override
  String toString() => message;
}
