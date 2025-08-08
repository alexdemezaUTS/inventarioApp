import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DetallePrestamoService {
  final _storage = const FlutterSecureStorage();
  final _baseUrl = 'https://gruposat.com.mx/inventarios/api';

  Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: 'token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> crearDetalle({
    required int idPrestamo,
    required int idMaterial,
    
  }) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/detalle-prestamos'),
      headers: await _headers(),
      body: jsonEncode({
        'idPrestamo': idPrestamo,
        'idMaterial': idMaterial,
        
      }),
    );

    if (res.statusCode == 201) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}: ${res.body}');
  }
  Future<void> crearDetallePrestamo({
  required int idPrestamo,
  required int idMaterial,
  
}) async {
  final res = await http.post(
    Uri.parse('$_baseUrl/detalle-prestamos'),
    headers: await _headers(),
    body: jsonEncode({
      'idPrestamo': idPrestamo,
      'idMaterial': idMaterial,
     
    }),
  );

  if (res.statusCode != 201) {
    throw Exception('Error al crear detalle: ${res.statusCode} ${res.body}');
  }
  
}
/* ------------- ELIMINAR DETALLE (idPrestamo + idMaterial) ------------- */
Future<void> eliminarDetallePrestamo({
  required int idPrestamo,
  required int idMaterial,
}) async {
  final res = await http.delete(
    Uri.parse('$_baseUrl/detalle-prestamos'),
    headers: await _headers(),
    body: jsonEncode({'idPrestamo': idPrestamo, 'idMaterial': idMaterial}),
  );

  if (res.statusCode != 200) {
    throw Exception('Error al eliminar detalle: ${res.statusCode} ${res.body}');
  }
}
Future<List<dynamic>> getMaterialesOcupados() async {
  // Llama al nuevo endpoint que creamos en Laravel
  final res = await http.get(
    Uri.parse('$_baseUrl/detalles-prestamo/ocupados'), // Asegúrate que _baseUrl sea correcto
    headers: await _headers(),
  );

  if (res.statusCode == 200) {
    return jsonDecode(res.body);
  }
  
  throw Exception('Error al cargar materiales ocupados: ${res.statusCode}');
}

}