import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../Models/cita_model.dart';
import '../Utils/constantes.dart';

class CitaController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static const String _coleccion = 'citas';

  final RxBool cargando = false.obs;
  final RxString errorMensaje = ''.obs;

  Future<bool> agendarCita(
      String vehiculo, String placa, DateTime fecha, String hora, String servicioId, String servicioNombre) async {
    errorMensaje.value = '';
    final String? uid = _auth.currentUser?.uid;
    if (uid == null || vehiculo.trim().isEmpty || placa.trim().isEmpty || servicioId.isEmpty) {
      errorMensaje.value = MensajesError.camposInvalidos;
      return false;
    }

    // No se agenda para hoy, solo desde mañana en adelante.
    final DateTime manana = DateTime.now().add(const Duration(days: 1));
    final DateTime soloManana = DateTime(manana.year, manana.month, manana.day);
    final DateTime soloFechaElegida = DateTime(fecha.year, fecha.month, fecha.day);
    if (soloFechaElegida.isBefore(soloManana)) {
      errorMensaje.value = 'Las citas se agendan desde mañana en adelante.';
      return false;
    }

    cargando.value = true;
    try {
      final String placaNormalizada = placa.trim().toUpperCase();
      // Mediodía UTC fijo; el día no cambia según quién vea.
      final DateTime soloFecha = DateTime.utc(fecha.year, fecha.month, fecha.day, 12);

      // Que no se repita el mismo vehículo y hora.
      final existentes = await _db
          .collection(_coleccion)
          .where('clienteId', isEqualTo: uid)
          .where('placa', isEqualTo: placaNormalizada)
          .where('fecha', isEqualTo: Timestamp.fromDate(soloFecha))
          .where('hora', isEqualTo: hora)
          .get();
      final bool yaTieneCita = existentes.docs.any((d) => d.data()['estado'] != 'cancelada');
      if (yaTieneCita) {
        errorMensaje.value = 'Este vehículo ya tiene una cita ese día a esa hora.';
        return false;
      }

      final doc = _db.collection(_coleccion).doc();
      await doc.set({
        'id': doc.id, 'clienteId': uid, 'vehiculo': vehiculo.trim(), 'placa': placaNormalizada,
        'fecha': Timestamp.fromDate(soloFecha), 'hora': hora, 'servicioId': servicioId,
        'servicioNombre': servicioNombre, 'estado': 'pendiente', 'fechaCreacion': DateTime.now(),
      });
      return true;
    } catch (e) {
      errorMensaje.value = MensajesError.generico;
      return false;
    } finally {
      cargando.value = false;
    }
  }

  Future<bool> cambiarEstado(String id, String nuevoEstado, {CitaModel? cita}) async {
    errorMensaje.value = '';
    cargando.value = true;
    try {
      await _db.collection(_coleccion).doc(id).update({'estado': nuevoEstado});
      if (cita != null) await _sincronizarVehiculo(cita, nuevoEstado);
      if (nuevoEstado == 'completada' && cita != null) await _registrarEnHistorial(cita);
      return true;
    } catch (e) {
      errorMensaje.value = MensajesError.generico;
      return false;
    } finally {
      cargando.value = false;
    }
  }

  // El vehículo sigue el estado de su cita.
  Future<void> _sincronizarVehiculo(CitaModel cita, String nuevoEstadoCita) async {
    final String? nuevoEstadoVehiculo = switch (nuevoEstadoCita) {
      'en_proceso' => EstadosVehiculo.enProceso,
      'completada' => EstadosVehiculo.listo,
      _ => null,
    };
    if (nuevoEstadoVehiculo == null) return;
    try {
      final vehiculos = await _db
          .collection('vehiculos')
          .where('clienteId', isEqualTo: cita.clienteId)
          .where('placa', isEqualTo: cita.placa)
          .limit(1)
          .get();
      if (vehiculos.docs.isEmpty) return;

      final doc = vehiculos.docs.first;
      final List<dynamic> historialActual = doc.data()['historialEstados'] as List<dynamic>? ?? [];
      await doc.reference.update({
        'estado': nuevoEstadoVehiculo,
        'historialEstados': [
          ...historialActual,
          {'estado': nuevoEstadoVehiculo, 'fecha': Timestamp.now()},
        ],
      });
    } catch (e) {
      // ignore: avoid_print
      print('No se pudo sincronizar el vehículo de la cita ${cita.id}: $e');
    }
  }

  Future<void> _registrarEnHistorial(CitaModel cita) async {
    try {
      // citaId evita duplicar el registro si se repite.
      final yaExiste =
          await _db.collection('historial').where('citaId', isEqualTo: cita.id).limit(1).get();
      if (yaExiste.docs.isNotEmpty) return;

      final vehiculos = await _db
          .collection('vehiculos')
          .where('clienteId', isEqualTo: cita.clienteId)
          .where('placa', isEqualTo: cita.placa)
          .limit(1)
          .get();
      if (vehiculos.docs.isEmpty) return;
      final doc = _db.collection('historial').doc();
      await doc.set({
        'id': doc.id,
        'vehiculoId': vehiculos.docs.first.id,
        'citaId': cita.id,
        'servicio': cita.servicioNombre,
        'fecha': DateTime.now(),
        'tecnicoId': _auth.currentUser?.uid ?? '',
      });
    } catch (e) {
      // ignore: avoid_print
      print('No se pudo generar el historial de la cita ${cita.id}: $e');
    }
  }
}
