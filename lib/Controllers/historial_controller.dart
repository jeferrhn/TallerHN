import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../Utils/constantes.dart';

class HistorialController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static const String _coleccion = 'historial';
  final RxBool cargando = false.obs;
  final RxString errorMensaje = ''.obs;

  // id, vehiculoId, fecha y tecnicoId se agregan solos.
  Future<bool> agregarRegistro(String vehiculoId, Map<String, dynamic> datos) async {
    errorMensaje.value = '';
    final String rol = GetStorage().read('rol') ?? '';
    final String? uid = _auth.currentUser?.uid;
    if (!Roles.esStaff(rol) || uid == null || vehiculoId.isEmpty || datos.isEmpty) {
      errorMensaje.value = MensajesError.camposInvalidos;
      return false;
    }

    cargando.value = true;
    try {
      final doc = _db.collection(_coleccion).doc();
      await doc.set({...datos, 'id': doc.id, 'vehiculoId': vehiculoId, 'fecha': DateTime.now(), 'tecnicoId': uid});
      return true;
    } catch (e) {
      errorMensaje.value = MensajesError.generico;
      return false;
    } finally {
      cargando.value = false;
    }
  }

  // Reparación única: crea historial de citas ya completadas.
  Future<int> repararHistorialFaltante() async {
    final String? uid = _auth.currentUser?.uid;
    if (uid == null) return 0;
    int creados = 0;
    final citas = await _db.collection('citas').where('estado', isEqualTo: 'completada').get();
    for (final citaDoc in citas.docs) {
      final Map<String, dynamic> cita = citaDoc.data();
      final yaExiste =
          await _db.collection(_coleccion).where('citaId', isEqualTo: citaDoc.id).limit(1).get();
      if (yaExiste.docs.isNotEmpty) continue;

      final vehiculos = await _db
          .collection('vehiculos')
          .where('clienteId', isEqualTo: cita['clienteId'])
          .where('placa', isEqualTo: cita['placa'])
          .limit(1)
          .get();
      if (vehiculos.docs.isEmpty) continue;

      final doc = _db.collection(_coleccion).doc();
      await doc.set({
        'id': doc.id,
        'vehiculoId': vehiculos.docs.first.id,
        'citaId': citaDoc.id,
        'servicio': cita['servicioNombre'] ?? 'Servicio',
        'fecha': DateTime.now(),
        'tecnicoId': uid,
      });
      creados++;
    }
    return creados;
  }
}
