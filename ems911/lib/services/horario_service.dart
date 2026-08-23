import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/horario.dart';

class HorarioService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'horarios';

  // Subir un nuevo horario mensual (el líder sube la matriz completa)
  Future<void> subirHorario(Horario horario) async {
    try {
      await _firestore.collection(_collection).add(horario.toFirestore());
      print('✅ Horario subido para ${horario.nombre}');
    } catch (e) {
      print('❌ Error al subir horario: $e');
      rethrow;
    }
  }

  // Subir múltiples horarios (la matriz completa)
  Future<void> subirMatriz(List<Horario> horarios) async {
    final batch = _firestore.batch();
    for (var horario in horarios) {
      final docRef = _firestore.collection(_collection).doc();
      batch.set(docRef, horario.toFirestore());
    }
    await batch.commit();
    print('✅ Matriz de horarios subida (${horarios.length} registros)');
  }

  // Obtener horario de un paramédico específico (por nombre)
  Stream<List<Horario>> getHorariosPorNombre(String nombre) {
    return _firestore
        .collection(_collection)
        .where('nombre', isEqualTo: nombre)
        .orderBy('fechaSubida', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Horario.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  // Obtener horarios de un mes específico (para el líder)
  Stream<List<Horario>> getHorariosPorMes(String mes) {
    return _firestore
        .collection(_collection)
        .where('mes', isEqualTo: mes)
        .orderBy('nombre')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Horario.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  // Obtener todos los horarios (para vista del líder)
  Stream<List<Horario>> getTodosHorarios() {
    return _firestore
        .collection(_collection)
        .orderBy('fechaSubida', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Horario.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  // Eliminar un horario (si el líder subió uno erróneo)
  Future<void> eliminarHorario(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
    print('🗑️ Horario eliminado: $id');
  }
}