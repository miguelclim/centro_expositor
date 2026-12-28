import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import 'usuario.dart';

class AuthException implements Exception {
  AuthException(this.message);
  final String message;
}

class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  Future<Usuario> iniciarSesion(String correo, String contrasena) async {
    try {
      final res = await _api.dio.post<Map<String, dynamic>>('/auth/login',
          data: {'correo': correo, 'contrasena': contrasena});
      return Usuario.fromJson(res.data!);
    } on DioException catch (e) {
      throw AuthException(switch (e.response?.statusCode) {
        401 => 'Usuario o contraseña incorrectos',
        400 => 'Revisa el formato del correo y la contraseña',
        429 => 'Demasiados intentos. Espera un minuto.',
        null => 'No hay conexión con el servidor',
        _ => 'El servidor tuvo un problema. Intenta de nuevo.',
      });
    }
  }

  /// Usuario de la sesión guardada, o null.
  Future<Usuario?> obtenerSesion() async {
    try {
      final res = await _api.dio.get<Map<String, dynamic>>('/auth/me');
      return Usuario.fromJson(res.data!);
    } on DioException {
      return null;
    }
  }

  Future<void> cerrarSesion() async {
    try {
      await _api.dio.post<void>('/auth/logout');
    } on DioException {
      // Sin conexión: al menos se borra la sesión del teléfono
    } finally {
      await _api.cookies.deleteAll();
    }
  }
}
