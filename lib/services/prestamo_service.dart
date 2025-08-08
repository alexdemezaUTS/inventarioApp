import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PrestamoService {
  final _storage = const FlutterSecureStorage();
  final _baseUrl = 'https://gruposat.com.mx/inventarios/api';

  // ------------------------------------------------------------------ HEADERS
  Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: 'token');
    if (token == null) throw Exception('No hay token guardado');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ----------------------------------------------------------- CREAR PRÉSTAMO
  Future<Map<String, dynamic>> crearPrestamo({
    int? idAlmacenOrigen,
    required int idAlmacenDestino,
    required DateTime fechaPrestamo,
    DateTime? fechaEntrega,
    String? detalles,
  }) async {
    final res = await http.post(
      Uri.parse('$_baseUrl/prestamos'),
      headers: await _headers(),
      body: jsonEncode({
        'idAlmacenOrigen': idAlmacenOrigen,
        'idAlmacenDestino': idAlmacenDestino,
        'fechaPrestamo': fechaPrestamo.toIso8601String().substring(0, 10),
        'fechaEntrega': fechaEntrega?.toIso8601String().substring(0, 10),
        'detalles': detalles,
      }),
    );

    if (res.statusCode == 201) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}: ${res.body}');
  }

  // --------------------------------------------------------- CAMBIAR ESTADO
  Future<Map<String, dynamic>> cambiarEstado({
    required int idPrestamo,
    required String nuevoEstado,
  }) async {
    final res = await http.patch(
      Uri.parse('$_baseUrl/prestamos/$idPrestamo/estado'),
      headers: await _headers(),
      body: jsonEncode({'estadoentrega': nuevoEstado}),
    );

    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Error ${res.statusCode}: ${res.body}');
  }

  // --------------------------------------------------------- OBTENER ID USER
  Future<int> _getUserId() async {
    // 1) Intenta leer la clave directa
    String? idStr = await _storage.read(key: 'idUsuario');

    // 2) Fallback: reconstruye desde el objeto user
    if (idStr == null || idStr.isEmpty) {
      final rawUser = await _storage.read(key: 'user');
      if (rawUser != null) {
        final user = jsonDecode(rawUser);
        final rawId = user['idUsuario'] ?? user['id'] ?? user['user_id'];
        if (rawId != null) {
          idStr = rawId.toString();
          await _storage.write(key: 'idUsuario', value: idStr);
        }
      }
    }

    if (idStr == null || idStr.isEmpty) {
      throw Exception('ID de usuario no encontrado. Vuelve a iniciar sesión.');
    }

    return int.parse(idStr.replaceAll(RegExp(r'[^0-9]'), ''));
  }

  // ------------------------------------------------- LISTAR PRÉSTAMOS USUARIO
  Future<List<Map<String, dynamic>>> obtenerPrestamosUsuario() async {
    try {
      final userId = await _getUserId();

      final res = await http.get(
        Uri.parse('$_baseUrl/prestamos?idEmpleado=$userId'),
        headers: await _headers(),
      );

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        // Devuelve siempre lista
        if (decoded is List) {
          return List<Map<String, dynamic>>.from(decoded);
        }
        if (decoded is Map<String, dynamic>) {
          return [decoded];
        }
        throw Exception('Formato de respuesta no reconocido');
      }

      if (res.statusCode == 401) {
        throw Exception('Sesión expirada, inicia sesión de nuevo');
      }

      throw Exception('Error ${res.statusCode}: ${res.body}');
    } catch (e) {
      throw Exception('Error al obtener préstamos: $e');
    }
  }
  Future<List<Map<String, dynamic>>> obtenerPrestamosPorAlmacen(
    int idAlmacenOrigen) async {
  try {
    final res = await http.get(
      Uri.parse('$_baseUrl/prestamos?idAlmacenOrigen=$idAlmacenOrigen'),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);
      if (decoded is List) return List<Map<String, dynamic>>.from(decoded);
      if (decoded is Map<String, dynamic>) return [decoded];
      throw Exception('Formato de respuesta no reconocido');
    }

    if (res.statusCode == 401) {
      throw Exception('Sesión expirada, inicia sesión de nuevo');
    }

    throw Exception('Error ${res.statusCode}: ${res.body}');
  } catch (e) {
    throw Exception('Error al obtener préstamos: $e');
  }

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

Future<List<Map<String, dynamic>>> obtenerTodosPrestamos() async {
  try {
    final res = await http.get(
      Uri.parse('$_baseUrl/prestamos'),
      headers: await _headers(),
    );

    if (res.statusCode == 200) {
      final decoded = jsonDecode(res.body);

      // Devuelve siempre lista
      if (decoded is List) {
        return List<Map<String, dynamic>>.from(decoded);
      }
      if (decoded is Map<String, dynamic>) {
        return [decoded];
      }
      throw Exception('Formato de respuesta no reconocido');
    }

    if (res.statusCode == 401) {
      throw Exception('Sesión expirada, inicia sesión de nuevo');
    }

    throw Exception('Error ${res.statusCode}: ${res.body}');
  } catch (e) {
    throw Exception('Error al obtener todos los préstamos: $e');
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

// Agregar o actualizar comentario de un préstamo
Future<Map<String, dynamic>> actualizarComentario({
  required int idPrestamo,
  required String comentario,
}) async {
  final res = await http.patch(
    Uri.parse('$_baseUrl/prestamos/$idPrestamo/comentario'),
    headers: await _headers(),
    body: jsonEncode({'comentarios': comentario}),
  );

  if (res.statusCode == 200) return jsonDecode(res.body);
  throw Exception('Error ${res.statusCode}: ${res.body}');
}
// En tu clase de servicio (ej. PrestamoService)

// NUEVO: Método para obtener la lista de materiales ocupados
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
  Future<Map<String, dynamic>> actualizarGuiaEnvio({
    required int idPrestamo,
    required String guiaEnvio,
  }) async {
    final res = await http.patch(
      Uri.parse('$_baseUrl/prestamos/$idPrestamo/guia-envio'),
      headers: await _headers(),
      body: jsonEncode({'guiaEnvio': guiaEnvio}),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception('Error al actualizar la guía de envío: ${res.statusCode} ${res.body}');
  }
Future<Map<String, dynamic>> actualizarGuiaDevolucion({
    required int idPrestamo,
    required String guiaDevolucion,
  }) async {
    final res = await http.patch(
      Uri.parse('$_baseUrl/prestamos/$idPrestamo/guia-devolucion'),
      headers: await _headers(),
      body: jsonEncode({'guiaDevolucion': guiaDevolucion}),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body);
    }
    throw Exception('Error al actualizar la guía de devolución: ${res.statusCode} ${res.body}');
  }
 }