import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _baseUrl = 'http://10.0.2.2:8000/api/login'; // Usa 10.0.2.2 en emuladores Android

  static Future<Map<String, dynamic>> login(String correo, String contrasena) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'correo': correo,
          'contrasena': contrasena,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        await _storage.write(key: 'token', value: data['token']);
        // Guardar idAlmacen también en almacenamiento seguro
        if (data['user']['idAlmacen'] != null) {
          await _storage.write(key: 'idAlmacen', value: data['user']['idAlmacen'].toString());
        }

        return {
          'success': true,
          'tipo_usuario': data['user']['tipo_usuario'],
          'nombre': data['user']['nombre'],
          'idAlmacen': data['user']['idAlmacen'],
        };
      } else {
        return {
          'success': false,
          'message': data['error'] ?? data['message'] ?? 'Error desconocido'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  static Future<bool> logout(String token) async {
    final url = Uri.parse('http://10.0.2.2:8000/api/logout');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      // Opcional: limpiar storage al cerrar sesión
      await _storage.delete(key: 'token');
      await _storage.delete(key: 'idAlmacen');
      return true;
    }
    return false;
  }

  // Método extra para obtener idAlmacen cuando lo necesites
  static Future<String?> getIdAlmacen() async {
    return await _storage.read(key: 'idAlmacen');
  }

  // Método extra para obtener token cuando lo necesites
  static Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }
}
