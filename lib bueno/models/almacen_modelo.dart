// lib/models/almacen_modelo.dart
class Almacen {
  final int idAlmacen;
  final String nombreAlmacen;

  Almacen({
    required this.idAlmacen,
    required this.nombreAlmacen,
  });

  factory Almacen.fromJson(Map<String, dynamic> json) {
    return Almacen(
      idAlmacen: json['idAlmacen'],
      nombreAlmacen: json['nombreAlmacen'],
    );
  }
  
}