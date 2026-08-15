import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../../Controllers/historial_controller.dart';
import '../../Controllers/vehiculo_controller.dart';
import '../../Models/cita_model.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';
import 'gestionar_citas_view.dart';

const String _kColeccionCitas = 'citas';
const String _kColeccionVehiculos = 'vehiculos';

bool _esHoy(DateTime fecha) {
  final DateTime hoy = DateTime.now();
  return fecha.year == hoy.year && fecha.month == hoy.month && fecha.day == hoy.day;
}

/// Junta fecha y hora; si falla, usa el día.
DateTime _fechaHoraCita(CitaModel cita) {
  try {
    final DateTime horaParseada = DateFormat('HH:mm').parse(cita.hora);
    return DateTime(
      cita.fecha.year,
      cita.fecha.month,
      cita.fecha.day,
      horaParseada.hour,
      horaParseada.minute,
    );
  } catch (_) {
    return cita.fecha;
  }
}

class InicioTallerView extends StatelessWidget {
  const InicioTallerView({super.key});

  // TEMPORAL: crea historial de citas ya completadas.
  Future<void> _repararHistorial(BuildContext context) async {
    final bool confirmar = await mostrarDialogoConfirmacion(
      'Reparar historial',
      'Esto crea el registro de historial de las citas que ya están completadas y todavía no lo tienen. Es seguro correrlo más de una vez.',
    );
    if (!confirmar) return;
    final int creados = await Get.put(HistorialController()).repararHistorialFaltante();
    mostrarSnackbar('Se crearon $creados registros de historial.', TipoSnackbar.exito);
  }

  // TEMPORAL: quita "observaciones" y "tecnicoAsignado" de los vehículos ya guardados.
  Future<void> _limpiarVehiculos(BuildContext context) async {
    final bool confirmar = await mostrarDialogoConfirmacion(
      'Limpiar vehículos',
      'Esto quita los campos "observaciones" y "tecnicoAsignado" de todos los vehículos. Es seguro correrlo más de una vez.',
    );
    if (!confirmar) return;
    final int actualizados = await Get.put(VehiculoController()).quitarCamposViejos();
    mostrarSnackbar('Se limpiaron $actualizados vehículos.', TipoSnackbar.exito);
  }

  // TEMPORAL: pone al día vehículos cuyo estado quedó atrasado.
  Future<void> _sincronizarVehiculos(BuildContext context) async {
    final bool confirmar = await mostrarDialogoConfirmacion(
      'Sincronizar vehículos',
      'Esto iguala el estado de cada vehículo con el de su cita más avanzada. Es seguro correrlo más de una vez.',
    );
    if (!confirmar) return;
    final int actualizados = await Get.put(VehiculoController()).sincronizarConCitas();
    mostrarSnackbar('Se pusieron al día $actualizados vehículos.', TipoSnackbar.exito);
  }

  @override
  Widget build(BuildContext context) {
    final String nombre = GetStorage().read('nombre') ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(nombre.isNotEmpty ? 'Hola, $nombre' : 'Inicio'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
        actions: [
          IconButton(
            icon: const Icon(Icons.build_circle_outlined),
            tooltip: 'Reparar historial (temporal)',
            onPressed: () => _repararHistorial(context),
          ),
          IconButton(
            icon: const Icon(Icons.cleaning_services_outlined),
            tooltip: 'Limpiar vehículos (temporal)',
            onPressed: () => _limpiarVehiculos(context),
          ),
          IconButton(
            icon: const Icon(Icons.sync_outlined),
            tooltip: 'Sincronizar vehículos (temporal)',
            onPressed: () => _sincronizarVehiculos(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Resumen de hoy',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 12),
            const _TarjetasResumen(),
            const SizedBox(height: 28),
            Text(
              'Citas pendientes de confirmar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 12),
            const _ListaPendientesConfirmar(),
          ],
        ),
      ),
    );
  }
}

class _TarjetasResumen extends StatelessWidget {
  const _TarjetasResumen();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection(_kColeccionCitas).snapshots(),
      builder: (context, snapshotCitas) {
        final int citasHoy = (snapshotCitas.data?.docs ?? []).where((doc) {
          final Timestamp? fechaTs = doc.data()['fecha'] as Timestamp?;
          return fechaTs != null && _esHoy(fechaTs.toDate()) && doc.data()['estado'] == 'confirmada';
        }).length;

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection(_kColeccionVehiculos).snapshots(),
          builder: (context, snapshotVehiculos) {
            final List<Map<String, dynamic>> vehiculos =
                (snapshotVehiculos.data?.docs ?? []).map((doc) => doc.data()).toList();
            final int enProceso =
                vehiculos.where((v) => v['estado'] == EstadosVehiculo.enProceso).length;
            final int listos = vehiculos.where((v) => v['estado'] == EstadosVehiculo.listo).length;

            final bool cargando =
                snapshotCitas.connectionState == ConnectionState.waiting ||
                    snapshotVehiculos.connectionState == ConnectionState.waiting;

            if (cargando) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            return Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icono: Icons.event_note,
                    color: ColoresApp.azulOscuro,
                    valor: '$citasHoy',
                    etiqueta: 'Citas hoy',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icono: Icons.build_circle_outlined,
                    color: Colors.blue,
                    valor: '$enProceso',
                    etiqueta: 'En proceso',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _StatCard(
                    icono: Icons.check_circle_outline,
                    color: Colors.green.shade700,
                    valor: '$listos',
                    etiqueta: 'Listos',
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icono;
  final Color color;
  final String valor;
  final String etiqueta;

  const _StatCard({
    required this.icono,
    required this.color,
    required this.valor,
    required this.etiqueta,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Icon(icono, color: color, size: 26),
            const SizedBox(height: 6),
            Text(valor, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(
              etiqueta,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListaPendientesConfirmar extends StatelessWidget {
  const _ListaPendientesConfirmar();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(_kColeccionCitas)
          .where('estado', isEqualTo: 'pendiente')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(MensajesError.servidorNoDisponible, textAlign: TextAlign.center),
            ),
          );
        }

        final List<CitaModel> pendientes = (snapshot.data?.docs ?? [])
            .map((doc) => CitaModel.fromJson(doc.data()))
            .toList()
          ..sort((a, b) => _fechaHoraCita(a).compareTo(_fechaHoraCita(b)));
        final List<CitaModel> ultimasTres = pendientes.take(3).toList();

        if (ultimasTres.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No hay citas pendientes de confirmar.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          );
        }

        return Column(
          children: [
            for (int i = 0; i < ultimasTres.length; i++)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  leading: const Icon(Icons.event_note, color: Colors.orange),
                  title: Text(ultimasTres[i].clienteNombre),
                  subtitle: Text(
                    '${ultimasTres[i].servicioNombre} · ${DateFormat("d 'de' MMMM", 'es').format(ultimasTres[i].fecha)} '
                    '· ${ultimasTres[i].hora}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Get.to(() => const GestionarCitasView()),
                ),
              ),
          ],
        );
      },
    );
  }
}
