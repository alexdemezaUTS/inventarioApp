// lib/services/almacen_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/almacen_modelo.dart';

class AlmacenService {
  final String baseUrl = 'https://gruposat.com.mx/inventarios/api/almacenes';

  Future<List<Almacen>> getAlmacenes() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List<dynamic> body = jsonDecode(response.body);
      return body.map((e) => Almacen.fromJson(e)).toList();
    } else {
      throw Exception('Error al cargar almacenes');
    }
  }

  Future<Almacen> getAlmacen(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      return Almacen.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al obtener el almacén');
    }
  }

  Future<void> createAlmacen(String nombreAlmacen) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'nombreAlmacen': nombreAlmacen}),
    );
    if (response.statusCode != 201) {
      throw Exception('Error al crear el almacén');
    }
  }

  Future<void> updateAlmacen(int id, String nombreAlmacen) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'nombreAlmacen': nombreAlmacen}),
    );
    if (response.statusCode != 200) {
      throw Exception('Error al actualizar el almacén');
    }
  }

  Future<void> deleteAlmacen(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Error al eliminar el almacén');
    }
  }
}
