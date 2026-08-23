import 'package:cloud_firestore/cloud_firestore.dart';

class Horario {
  String? id;
  String mes;
  String anio;
  String ambulancia;
  String funcion;
  String nombre;
  String guardia;
  Map<int, String> dias; // Internamente usamos int para los días
  int totalHoras;
  String? observaciones;
  DateTime fechaSubida;

  Horario({
    this.id,
    required this.mes,
    required this.anio,
    required this.ambulancia,
    required this.funcion,
    required this.nombre,
    required this.guardia,
    required this.dias,
    required this.totalHoras,
    this.observaciones,
    required this.fechaSubida,
  });

  // Convertir desde Firestore
  factory Horario.fromFirestore(Map<String, dynamic> data, String id) {
    // Firestore guarda las claves como Strings, las convertimos a int
    Map<int, String> diasMap = {};
    if (data['dias'] != null) {
      Map<String, dynamic> rawDias = Map<String, dynamic>.from(data['dias']);
      rawDias.forEach((key, value) {
        int diaInt = int.tryParse(key) ?? 0;
        if (diaInt > 0) {
          diasMap[diaInt] = value.toString();
        }
      });
    }

    return Horario(
      id: id,
      mes: data['mes'] ?? '',
      anio: data['anio'] ?? '',
      ambulancia: data['ambulancia'] ?? '',
      funcion: data['funcion'] ?? '',
      nombre: data['nombre'] ?? '',
      guardia: data['guardia'] ?? '',
      dias: diasMap,
      totalHoras: data['totalHoras'] ?? 0,
      observaciones: data['observaciones'],
      fechaSubida: (data['fechaSubida'] as Timestamp).toDate(),
    );
  }

  // Convertir a Firestore
  Map<String, dynamic> toFirestore() {
    // Convertir Map<int, String> a Map<String, String> para Firestore
    Map<String, String> diasString = {};
    dias.forEach((key, value) {
      diasString[key.toString()] = value;
    });

    return {
      'mes': mes,
      'anio': anio,
      'ambulancia': ambulancia,
      'funcion': funcion,
      'nombre': nombre,
      'guardia': guardia,
      'dias': diasString,
      'totalHoras': totalHoras,
      'observaciones': observaciones,
      'fechaSubida': FieldValue.serverTimestamp(),
    };
  }
}