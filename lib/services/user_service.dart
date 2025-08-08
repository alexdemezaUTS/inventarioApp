// lib/services/user_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_modelo.dart';

class UserService {
  final String baseUrl = 'https://gruposat.com.mx/inventarios/api/users';

  Future<List<Usuario>> getUsuarios() async {
    final res = await http.get(Uri.parse(baseUrl));
    if (res.statusCode == 200) {
      List jsonList = jsonDecode(res.body);
      return jsonList.map((u) => Usuario.fromJson(u)).toList();
    } else {
      throw Exception('Error al cargar usuarios');
    }
  }

  Future<void> updateUsuario(int id, Usuario user) async {
    final res = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );
    if (res.statusCode != 200) {
      throw Exception('Error al actualizar usuario');
    }
  }

  Future<void> deleteUsuario(int id) async {
    final res = await http.delete(Uri.parse('$baseUrl/$id'));
    if (res.statusCode != 200) {
      throw Exception('Error al eliminar usuario');
    }
  }
}
