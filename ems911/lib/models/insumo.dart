import 'package:cloud_firestore/cloud_firestore.dart';

class Insumo {
  String? id;
  String codigo;
  String nombre;
  String seccion;
  int cantidadIdeal;
  String unidad;
  String? observaciones;

  // Campos del checklist (llenados por paramédico)
  int cantidadReal;
  int egreso;
  int reposicion;
  String? observacionChecklist;

  DateTime? fechaActualizacion;

  Insumo({
    this.id,
    required this.codigo,
    required this.nombre,
    required this.seccion,
    required this.cantidadIdeal,
    required this.unidad,
    this.observaciones,
    this.cantidadReal = 0,
    this.egreso = 0,
    this.reposicion = 0,
    this.observacionChecklist,
    this.fechaActualizacion,
  });

  // ----- GETTERS DE COMPATIBILIDAD (para que las pantallas de admin funcionen) -----
  String get categoria => seccion;         // Admin espera 'categoria'
  int get stockIdeal => cantidadIdeal;     // Admin espera 'stockIdeal'
  int get stockActual => cantidadReal;     // Admin espera 'stockActual'

  // ----- MÉTODOS DE CONVERSIÓN -----
  factory Insumo.fromFirestore(Map<String, dynamic> data, String id) {
    return Insumo(
      id: id,
      codigo: data['codigo'] ?? '',
      nombre: data['nombre'] ?? '',
      seccion: data['seccion'] ?? 'General',
      cantidadIdeal: data['cantidadIdeal'] ?? 0,
      unidad: data['unidad'] ?? 'unidades',
      observaciones: data['observaciones'],
      cantidadReal: data['cantidadReal'] ?? 0,
      egreso: data['egreso'] ?? 0,
      reposicion: data['reposicion'] ?? 0,
      observacionChecklist: data['observacionChecklist'],
      fechaActualizacion: (data['fechaActualizacion'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'codigo': codigo,
      'nombre': nombre,
      'seccion': seccion,
      'cantidadIdeal': cantidadIdeal,
      'unidad': unidad,
      'observaciones': observaciones,
      'cantidadReal': cantidadReal,
      'egreso': egreso,
      'reposicion': reposicion,
      'observacionChecklist': observacionChecklist,
      'fechaActualizacion': FieldValue.serverTimestamp(),
    };
  }

  int get total => cantidadReal - egreso + reposicion;
}