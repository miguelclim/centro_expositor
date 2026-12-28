import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

import 'secure_cookie_storage.dart';

const apiUrl = String.fromEnvironment('API_URL');

class ApiClient {
  ApiClient() {
    dio.interceptors.add(CookieManager(cookies));
    _retry.interceptors.add(CookieManager(cookies));
    dio.interceptors.add(InterceptorsWrapper(onError: _onError));
  }

  final cookies = PersistCookieJar(storage: SecureCookieStorage());
  final dio = Dio(_options);
  final _retry = Dio(_options); // sin renovación, evita ciclos
  Future<void>? _renewing;
  void Function()? onSessionExpired;

  static final _options = BaseOptions(
    baseUrl: apiUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
  );

  Future<void> _onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final req = err.requestOptions;
    if (err.response?.statusCode != 401 || req.path == '/auth/login') {
      return handler.next(err);
    }
    try {
      // Varias peticiones con 401 comparten una sola renovación
      await (_renewing ??= _retry
          .post<void>('/auth/renovar')
          .whenComplete(() => _renewing = null));
      // Quita la cookie vieja para que se use la nueva
      req.headers.remove(HttpHeaders.cookieHeader);
      handler.resolve(await _retry.fetch<dynamic>(req));
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await cookies.deleteAll();
        onSessionExpired?.call();
      }
      handler.next(e);
    }
  }
}
