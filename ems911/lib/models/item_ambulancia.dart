class ItemAmbulancia {
  String id; // ID del documento en Firestore
  String nombre;
  String cubiculo;
  int stockIdeal;
  int cantidadReal;
  int egreso;
  int reposicion;
  String observacion;
  String? baseId; // Para saber a qué base pertenece

  ItemAmbulancia({
    required this.id,
    required this.nombre,
    required this.cubiculo,
    required this.stockIdeal,
    this.cantidadReal = 0,
    this.egreso = 0,
    this.reposicion = 0,
    this.observacion = '',
    this.baseId,
  });

  // Convertir desde Firestore
  factory ItemAmbulancia.fromFirestore(String id, Map<String, dynamic> data) {
    return ItemAmbulancia(
      id: id,
      nombre: data['nombre'] ?? '',
      cubiculo: data['cubiculo'] ?? '',
      stockIdeal: data['stockIdeal'] ?? 0,
      cantidadReal: data['cantidadReal'] ?? 0,
      egreso: data['egreso'] ?? 0,
      reposicion: data['reposicion'] ?? 0,
      observacion: data['observacion'] ?? '',
      baseId: data['baseId'],
    );
  }

  // Convertir a Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'nombre': nombre,
      'cubiculo': cubiculo,
      'stockIdeal': stockIdeal,
      'cantidadReal': cantidadReal,
      'egreso': egreso,
      'reposicion': reposicion,
      'observacion': observacion,
      'baseId': baseId,
    };
  }

  // Calcular total disponible
  int get total {
    return cantidadReal - egreso + reposicion;
  }
}
