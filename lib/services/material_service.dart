import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/material_modelo.dart';

class MaterialService {
  // Prefijo base SIN la última parte “/materiales”
  final String _baseApi = 'https://gruposat.com.mx/inventarios/api';

  // ----------------------------------------------------------------- LISTAR
  Future<List<MaterialItem>> getMateriales() async {
    final res = await http.get(Uri.parse('$_baseApi/materiales'));
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => MaterialItem.fromJson(e)).toList();
    }
    throw Exception('Error al cargar materiales');
  }

  // --------------------------------------------------------------- CREAR
  Future<MaterialItem> createMaterial(MaterialItem item) async {
    final res = await http.post(
      Uri.parse('$_baseApi/materiales'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode == 201) {
      return MaterialItem.fromJson(jsonDecode(res.body));
    }
    throw Exception('Error al crear material');
  }

  // -------------------------------------------------------------- UPDATE
  Future<MaterialItem> updateMaterial(int id, MaterialItem item) async {
    final res = await http.put(
      Uri.parse('$_baseApi/materiales/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(item.toJson()),
    );
    if (res.statusCode == 200) {
      return MaterialItem.fromJson(jsonDecode(res.body));
    }
    throw Exception('Error al actualizar material');
  }

  // -------------------------------------------------------------- DELETE
  Future<void> deleteMaterial(int id) async {
    final res = await http.delete(Uri.parse('$_baseApi/materiales/$id'));
    if (res.statusCode != 200) {
      throw Exception('Error al eliminar material');
    }
  }

  // ---------------------------------- LISTAR POR ALMACÉN (corregido)
  Future<List<MaterialItem>> getMaterialesPorAlmacen(int idAlmacen) async {
    final res = await http.get(
      Uri.parse('$_baseApi/materiales/almacen/$idAlmacen'),
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => MaterialItem.fromJson(e)).toList();
    }
    throw Exception(
        'Error al cargar materiales (${res.statusCode}): ${res.body}');
  }
}
