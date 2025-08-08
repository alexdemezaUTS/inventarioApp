import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _baseUrl =
      'https://gruposat.com.mx/inventarios/api/login'; // 10.0.2.2 si usas emulador Android

  /// Inicia sesión y guarda token + datos del usuario
  static Future<Map<String, dynamic>> login(
    String correo,
    String contrasena,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'correo': correo, 'contrasena': contrasena}),
      );

      final data = jsonDecode(response.body);
      // print('Respuesta completa login: $data'); // Debug opcional

      if (response.statusCode == 200) {
        final userJson = data['user'];

        // Detecta el campo correcto para el ID
        final dynamic rawId =
            userJson['idUsuario'] ?? userJson['id'] ?? userJson['user_id'];
        if (rawId == null) {
          throw Exception('El backend no envió ningún ID de usuario');
        }

        final idString = rawId.toString();

        // Guarda todo en SecureStorage
        await _storage.write(key: 'token', value: data['token']);
        await _storage.write(key: 'user', value: jsonEncode(userJson));
        await _storage.write(key: 'idUsuario', value: idString);
        await _storage.write(
          key: 'idAlmacen',
          value: userJson['idAlmacen']?.toString() ?? '',
        );

        // Devuelve datos a la UI
        return {
          'success': true,
          'tipo_usuario': userJson['tipo_usuario'],
          'nombre': userJson['nombre'],
          'idAlmacen': userJson['idAlmacen'],
          'idUsuario': idString,
        };
      }

      // Error 4xx / 5xx
      return {
        'success': false,
        'message': data['error'] ?? data['message'] ?? 'Error desconocido'
      };
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// Cierra sesión y limpia el storage
  static Future<bool> logout() async {
    final token = await _storage.read(key: 'token');
    if (token == null) return false;

    final res = await http.post(
      Uri.parse('https://gruposat.com.mx/inventarios/api/logout'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (res.statusCode == 200) {
      await _storage.deleteAll();
      return true;
    }
    return false;
  }

  // Helpers ---------------------------------------------------------------
  static Future<String?> getIdAlmacen() async =>
      _storage.read(key: 'idAlmacen');

  static Future<String?> getToken() async => _storage.read(key: 'token');
}
