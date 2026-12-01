import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'timezone_offset_interceptor.dart';
import 'token_storage.dart';
import '../security/app_check.dart';
import '../telemetry/http_error_interceptor.dart';
import '../telemetry/performance_interceptor.dart';

/// URL base do gateway. Em dev local: Android emulator usa 10.0.2.2 (não localhost),
/// iOS simulator/desktop usa localhost. Sobrescreva com:
///   flutter run --dart-define=API_BASE_URL=http://SEU_IP:3000
const _defaultBaseUrl = 'http://10.0.2.2:3000';
const _baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: _defaultBaseUrl);

/// Build de release só fala com a API por HTTPS: um build sem API_BASE_URL (ou com http)
/// mandaria token e dados pessoais em texto puro. Falha cedo em vez de vazar.
String resolveBaseUrl({String baseUrl = _baseUrl, bool release = kReleaseMode}) {
  if (release && !baseUrl.startsWith('https://')) {
    throw StateError('Release builds require an https API_BASE_URL');
  }
  return baseUrl;
}

class ApiClient {
  ApiClient(this._tokenStorage, {void Function()? onUnauthorized})
      : _dio = Dio(BaseOptions(
          baseUrl: resolveBaseUrl(),
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
        )) {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _tokenStorage.read();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          await _tokenStorage.clear();
          onUnauthorized?.call();
        }
        handler.next(error);
      },
    ));
    _dio.interceptors.add(TimezoneOffsetInterceptor());
    _dio.interceptors.add(AppCheckInterceptor());
    _dio.interceptors.add(PerformanceInterceptor());
    _dio.interceptors.add(HttpErrorInterceptor());
  }

  final Dio _dio;
  final TokenStorage _tokenStorage;

  Dio get dio => _dio;
}
