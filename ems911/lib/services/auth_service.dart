import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<User?> registerWithEmail(String email, String password, String nombre, String rol) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;
      await _firestore.collection('usuarios').doc(user!.uid).set({
        'nombre': nombre,
        'email': email,
        'rol': rol,
        'uid': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      print('✅ Usuario registrado: ${user.email} con UID: ${user.uid}');
      return user;
    } catch (e) {
      print('❌ Error en registro: $e');
      return null;
    }
  }

  Future<User?> loginWithEmail(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('✅ Usuario logueado: ${result.user?.email} con UID: ${result.user?.uid}');
      return result.user;
    } catch (e) {
      print('❌ Error en login: $e');
      return null;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    print('🔓 Sesión cerrada');
  }

  Future<String> getUserRole(String uid) async {
    try {
      print('🔍 Buscando rol para UID: $uid');
      if (uid.isEmpty) return 'paramedico';

      QuerySnapshot query = await _firestore
          .collection('usuarios')
          .where('uid', isEqualTo: uid)
          .limit(1)
          .get();

      print('📄 Documentos encontrados: ${query.docs.length}');
      if (query.docs.isEmpty) {
        print('❌ No se encontró documento con uid = $uid');
        return 'paramedico';
      }

      Map<String, dynamic>? data = query.docs.first.data() as Map<String, dynamic>?;
      if (data == null) return 'paramedico';

      print('📋 Datos: $data');
      String? rol = data['rol'] as String?;
      print('✅ Rol encontrado: "$rol"');
      return rol ?? 'paramedico';
    } catch (e) {
      print('❌ ERROR al leer rol: $e');
      return 'paramedico';
    }
  }

  User? getCurrentUser() => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}