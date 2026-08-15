import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../Models/vehiculo_model.dart';
import '../Utils/constantes.dart';

class VehiculoController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static const String _coleccion = 'vehiculos';
  final RxBool cargando = false.obs;
  final RxString errorMensaje = ''.obs;

  Future<bool> registrarVehiculo(
      String placa, String marca, String modelo, int anno, String color) async {
    errorMensaje.value = '';
    final String? uid = _auth.currentUser?.uid;
    if (uid == null ||
        placa.trim().isEmpty ||
        marca.trim().isEmpty ||
        modelo.trim().isEmpty) {
      errorMensaje.value = MensajesError.camposInvalidos;
      return false;
    }
    cargando.value = true;
    final String placaNormalizada = placa.trim().toUpperCase();
    try {
      // 3 intentos con espera creciente ante cortes de red.
      const List<Duration> esperas = [
        Duration(seconds: 2),
        Duration(seconds: 4)
      ];
      for (int intento = 0; intento <= esperas.length; intento++) {
        try {
          final existentes = await _db
              .collection(_coleccion)
              .where('clienteId', isEqualTo: uid)
              .where('placa', isEqualTo: placaNormalizada)
              .get();
          if (existentes.docs.isNotEmpty) {
            errorMensaje.value = 'Ya tienes un vehículo con esa placa.';
            return false;
          }

          final doc = _db.collection(_coleccion).doc();
          final DateTime ahora = DateTime.now();
          final VehiculoModel vehiculo = VehiculoModel(
            id: doc.id,
            clienteId: uid,
            placa: placaNormalizada,
            marca: marca.trim(),
            modelo: modelo.trim(),
            anno: anno,
            color: color.trim(),
            estado: EstadosVehiculo.enEspera,
            fechaIngreso: ahora,
            historialEstados: [
              HistorialEstadoVehiculo(
                  estado: EstadosVehiculo.enEspera, fecha: ahora)
            ],
          );
          await doc.set(vehiculo.toJson());
          return true;
        } catch (e) {
          if (intento == esperas.length) rethrow;
          await Future.delayed(esperas[intento]);
        }
      }
      return false;
    } catch (e) {
      errorMensaje.value = MensajesError.generico;
      return false;
    } finally {
      cargando.value = false;
    }
  }

  Future<bool> actualizarEstado(String id, String nuevoEstado) async {
    errorMensaje.value = '';
    cargando.value = true;
    try {
      final doc = await _db.collection(_coleccion).doc(id).get();
      if (!doc.exists) {
        errorMensaje.value = 'El vehículo ya no existe.';
        return false;
      }
      final VehiculoModel vehiculo = VehiculoModel.fromJson(doc.data()!);
      final List<Map<String, dynamic>> nuevoHistorial = [
        ...vehiculo.historialEstados.map((h) => h.toJson()),
        HistorialEstadoVehiculo(estado: nuevoEstado, fecha: DateTime.now())
            .toJson(),
      ];
      await _db
          .collection(_coleccion)
          .doc(id)
          .update({'estado': nuevoEstado, 'historialEstados': nuevoHistorial});

      // Si el vehículo queda "listo", su cita se completa.
      if (nuevoEstado == EstadosVehiculo.listo) {
        final base = _db
            .collection('citas')
            .where('clienteId', isEqualTo: vehiculo.clienteId)
            .where('placa', isEqualTo: vehiculo.placa);
        final citasConfirmadas =
            await base.where('estado', isEqualTo: 'confirmada').get();
        final citasEnProceso =
            await base.where('estado', isEqualTo: 'en_proceso').get();
        for (final cita in [...citasConfirmadas.docs, ...citasEnProceso.docs]) {
          await cita.reference.update({'estado': 'completada'});
          await _registrarEnHistorial(vehiculo.id, cita.id,
              cita.data()['servicioNombre'] as String? ?? 'Servicio');
        }
      }
      return true;
    } catch (e) {
      errorMensaje.value = MensajesError.generico;
      return false;
    } finally {
      cargando.value = false;
    }
  }

  // Reparación única: iguala vehículos ya atrasados con sus citas.
  Future<int> sincronizarConCitas() async {
    final citas = await _db.collection('citas').get();
    final Map<String, ({String clienteId, String placa, String estado})>
        mejorPorVehiculo = {};

    for (final doc in citas.docs) {
      final Map<String, dynamic> datos = doc.data();
      final String? nuevoEstado = switch (datos['estado'] as String? ?? '') {
        'en_proceso' => EstadosVehiculo.enProceso,
        'completada' => EstadosVehiculo.listo,
        _ => null,
      };
      if (nuevoEstado == null) continue;

      final String clienteId = datos['clienteId'] as String? ?? '';
      final String placa = datos['placa'] as String? ?? '';
      final String clave = '$clienteId|$placa';
      final actual = mejorPorVehiculo[clave];
      if (actual == null ||
          (actual.estado == EstadosVehiculo.enProceso &&
              nuevoEstado == EstadosVehiculo.listo)) {
        mejorPorVehiculo[clave] =
            (clienteId: clienteId, placa: placa, estado: nuevoEstado);
      }
    }

    int actualizados = 0;
    for (final destino in mejorPorVehiculo.values) {
      final vehiculos = await _db
          .collection(_coleccion)
          .where('clienteId', isEqualTo: destino.clienteId)
          .where('placa', isEqualTo: destino.placa)
          .limit(1)
          .get();
      if (vehiculos.docs.isEmpty) continue;

      final doc = vehiculos.docs.first;
      if (doc.data()['estado'] == destino.estado) continue;
      final List<dynamic> historialActual =
          doc.data()['historialEstados'] as List<dynamic>? ?? [];
      await doc.reference.update({
        'estado': destino.estado,
        'historialEstados': [
          ...historialActual,
          {'estado': destino.estado, 'fecha': Timestamp.now()},
        ],
      });
      actualizados++;
    }
    return actualizados;
  }

  // Reparación única: quita campos viejos de vehículos guardados.
  Future<int> quitarCamposViejos() async {
    final snapshot = await _db.collection(_coleccion).get();
    int actualizados = 0;
    for (final doc in snapshot.docs) {
      final Map<String, dynamic> datos = doc.data();
      if (!datos.containsKey('observaciones') &&
          !datos.containsKey('tecnicoAsignado')) continue;
      await doc.reference.update({
        'observaciones': FieldValue.delete(),
        'tecnicoAsignado': FieldValue.delete(),
      });
      actualizados++;
    }
    return actualizados;
  }

  Future<void> _registrarEnHistorial(
      String vehiculoId, String citaId, String servicioNombre) async {
    try {
      // citaId evita duplicar el registro si se repite.
      final yaExiste = await _db
          .collection('historial')
          .where('citaId', isEqualTo: citaId)
          .limit(1)
          .get();
      if (yaExiste.docs.isNotEmpty) return;

      final doc = _db.collection('historial').doc();
      await doc.set({
        'id': doc.id,
        'vehiculoId': vehiculoId,
        'citaId': citaId,
        'servicio': servicioNombre,
        'fecha': DateTime.now(),
        'tecnicoId': _auth.currentUser?.uid ?? '',
      });
    } catch (e) {
      // ignore: avoid_print
      print('No se pudo generar el historial del vehículo $vehiculoId: $e');
    }
  }
}
