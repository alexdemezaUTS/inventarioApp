import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/material_modelo.dart';

class MaterialService {
  final String baseUrl = 'https://gruposat.com.mx/inventarios/api/materiales';

  Future<List<MaterialItem>> getMaterialesPorAlmacen(int idAlmacen) async {
    final response = await http.get(Uri.parse('$baseUrl?idAlmacen=$idAlmacen'));
    if (response.statusCode == 200) {
      final List lista = json.decode(response.body);
      return lista.map((e) => MaterialItem.fromJson(e)).toList();
    } else {
      throw Exception('Error al cargar materiales');
    }
  }

  Future<MaterialItem> createMaterial(MaterialItem item) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(item.toJson()),
    );
    if (response.statusCode == 201) {
      return MaterialItem.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al crear material');
    }
  }

  Future<MaterialItem> updateMaterial(int id, MaterialItem item) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(item.toJson()),
    );
    if (response.statusCode == 200) {
      return MaterialItem.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error al actualizar material');
    }
  }

  Future<void> deleteMaterial(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200) {
      throw Exception('Error al eliminar material');
    }
  }
}