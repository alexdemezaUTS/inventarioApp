class MaterialItem {
  final int idMaterial;
  final String nombreMaterial;
  final String marcaMaterial;
  final String? numeroSerie;
  final String? descripcionMaterial;
  final String? color;
  final String? estatus;
  final String? estado; // 👈 NUEVO CAMPO
  final int idAlmacen;
  final String? nombreAlmacen;

  MaterialItem({
    required this.idMaterial,
    required this.nombreMaterial,
    required this.marcaMaterial,
    this.numeroSerie,
    this.descripcionMaterial,
    this.color,
    this.estatus,
    this.estado, // 👈 AGREGADO
    required this.idAlmacen,
    this.nombreAlmacen,
  });

  factory MaterialItem.fromJson(Map<String, dynamic> json) {
    return MaterialItem(
      idMaterial: json['idMaterial'],
      nombreMaterial: json['nombreMaterial'],
      marcaMaterial: json['marcaMaterial'],
      numeroSerie: json['numeroSerie'],
      descripcionMaterial: json['descripcionMaterial'],
      color: json['color'],
      estatus: json['estatus'],
      estado: json['estado'], // 👈 MAPEADO
      idAlmacen: json['idAlmacen'],
      nombreAlmacen: json['nombreAlmacen'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idMaterial': idMaterial,
      'nombreMaterial': nombreMaterial,
      'marcaMaterial': marcaMaterial,
      'numeroSerie': numeroSerie,
      'descripcionMaterial': descripcionMaterial,
      'color': color,
      'estatus': estatus,
      'estado': estado, // 👈 EXPORTADO
      'idAlmacen': idAlmacen,
      
    };
  }
}
