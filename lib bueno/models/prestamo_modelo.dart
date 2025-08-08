// lib/models/prestamo_model.dart
class Prestamo {
  final int idPrestamo;
  final int idAlmacenOrigen;
  final int idAlmacenDestino;
  final String fechaPrestamo;
  final String? fechaEntrega;
  final String? detalles;
  final String estadoentrega;

  Prestamo({
    required this.idPrestamo,
    required this.idAlmacenOrigen,
    required this.idAlmacenDestino,
    required this.fechaPrestamo,
    this.fechaEntrega,
    this.detalles,
    required this.estadoentrega,
  });

  factory Prestamo.fromJson(Map<String, dynamic> json) => Prestamo(
        idPrestamo: json['idPrestamo'],
        idAlmacenOrigen: json['idAlmacenOrigen'],
        idAlmacenDestino: json['idAlmacenDestino'],
        fechaPrestamo: json['fechaPrestamo'],
        fechaEntrega: json['fechaEntrega'],
        detalles: json['detalles'],
        estadoentrega: json['estadoentrega'],
      );
}
