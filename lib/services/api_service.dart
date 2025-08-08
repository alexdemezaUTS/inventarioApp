import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/almacen_modelo.dart';

class ApiService {
  static const String _baseUrl = 'https://gruposat.com.mx/inventarios/api'; // Para emulador Android
  // static const String _baseUrl = 'http://localhost:8000/api'; // Para iOS

  static Future<List<Almacen>> getAlmacenes() async {
    print('Solicitando almacenes a: $_baseUrl/almacenes');
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/almacenes'),
        headers: {'Accept': 'application/json'},
      );

      print('Respuesta del servidor: ${response.statusCode}');
      print('Cuerpo de la respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Almacen.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar almacenes: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en getAlmacenes: $e');
      throw Exception('Error de conexión: $e');
    }
  }

  static Future<Map<String, dynamic>> registerUser(Map<String, dynamic> userData) async {
    print('Registrando usuario con datos: $userData');
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/register'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode(userData),
      );

      print('Respuesta del registro: ${response.statusCode}');
      print('Cuerpo de la respuesta: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Error al registrar: ${response.statusCode}');
      }
    } catch (e) {
      print('Error en registerUser: $e');
      throw Exception('Error de conexión: $e');
    }
  }
}