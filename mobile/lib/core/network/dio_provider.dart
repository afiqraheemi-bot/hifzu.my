import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hifzu_mobile/core/config/app_environment.dart';
import 'package:hifzu_mobile/core/network/interceptors/auth_interceptor.dart';
import 'package:hifzu_mobile/core/network/interceptors/error_interceptor.dart';
import 'package:hifzu_mobile/core/storage/token_storage.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.current.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      contentType: Headers.jsonContentType,
    ),
  );

  dio.interceptors.addAll([
    AuthInterceptor(ref.watch(tokenStorageProvider)),
    ErrorInterceptor(),
  ]);

  return dio;
});
