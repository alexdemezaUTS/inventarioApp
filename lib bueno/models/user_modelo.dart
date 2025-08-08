class Usuario {
  final int idUsuario;
  final String nombreUsuario;
  final String primerApellido;
  final String segundoApellido;
  final String correo;
  final String? celular;
  final int tipoUsuario;
  final int? idAlmacen;
  final String? nombreAlmacen; // <- NUEVO

  Usuario({
    required this.idUsuario,
    required this.nombreUsuario,
    required this.primerApellido,
    required this.segundoApellido,
    required this.correo,
    this.celular,
    required this.tipoUsuario,
    this.idAlmacen,
    this.nombreAlmacen,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      idUsuario: json['idUsuario'],
      nombreUsuario: json['nombreUsuario'],
      primerApellido: json['primerApellido'],
      segundoApellido: json['segundoApellido'],
      correo: json['correo'],
      celular: json['celular'],
      tipoUsuario: int.parse(json['tipo_usuario']),
      idAlmacen: json['idAlmacen'],
      nombreAlmacen: json['nombreAlmacen'], // <- NUEVO
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idUsuario': idUsuario,
      'nombreUsuario': nombreUsuario,
      'primerApellido': primerApellido,
      'segundoApellido': segundoApellido,
      'correo': correo,
      'celular': celular,
      'tipo_usuario': tipoUsuario.toString(),
      'idAlmacen': idAlmacen,
      'nombreAlmacen': nombreAlmacen, // <- NUEVO
    };
  }
}

