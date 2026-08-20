import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/insumo.dart';

class InsumoService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'insumos';

  // Obtener todos los insumos (Stream en tiempo real)
  Stream<List<Insumo>> getInsumos() {
    return _firestore
        .collection(_collection)
        .orderBy('nombre')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Insumo.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  // Agregar nuevo insumo
  Future<void> addInsumo(Insumo insumo) async {
    try {
      await _firestore.collection(_collection).add(insumo.toFirestore());
      print('✅ Insumo agregado: ${insumo.nombre}');
    } catch (e) {
      print('❌ Error al agregar insumo: $e');
      rethrow;
    }
  }

  // Actualizar insumo existente
  Future<void> updateInsumo(Insumo insumo) async {
    if (insumo.id == null) {
      throw Exception('El insumo no tiene ID');
    }
    try {
      await _firestore
          .collection(_collection)
          .doc(insumo.id)
          .update(insumo.toFirestore());
      print('✅ Insumo actualizado: ${insumo.nombre}');
    } catch (e) {
      print('❌ Error al actualizar insumo: $e');
      rethrow;
    }
  }

  // Eliminar insumo
  Future<void> deleteInsumo(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
      print('✅ Insumo eliminado: $id');
    } catch (e) {
      print('❌ Error al eliminar insumo: $e');
      rethrow;
    }
  }

  // Obtener un insumo por ID (para editar)
  Future<Insumo?> getInsumoById(String id) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(_collection).doc(id).get();
      if (!doc.exists) return null;
      return Insumo.fromFirestore(doc.data() as Map<String, dynamic>, id);
    } catch (e) {
      print('❌ Error al obtener insumo: $e');
      return null;
    }
  }
}