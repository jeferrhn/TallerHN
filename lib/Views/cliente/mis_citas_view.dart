import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/cita_controller.dart';
import '../../Models/cita_model.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';
import 'agendar_cita_view.dart';

class MisCitasView extends StatefulWidget {
  const MisCitasView({super.key});

  @override
  State<MisCitasView> createState() => _MisCitasViewState();
}

class _MisCitasViewState extends State<MisCitasView> {
  // Sube en cada "Reintentar": fuerza una consulta nueva a Firestore.
  int _intento = 0;

  Color _colorEstado(String estado) {
    switch (estado) {
      case 'pendiente':
        return Colors.orange;
      case 'confirmada':
        return Colors.blue;
      case 'en_proceso':
        return Colors.purple;
      case 'completada':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Future<void> _cancelar(
      BuildContext context, CitaController controller, String id) async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar cita'),
        content: const Text('¿Seguro que quieres cancelar esta cita?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sí, cancelar')),
        ],
      ),
    );
    if (confirmar != true) return;

    final bool exito = await controller.cambiarEstado(id, 'cancelada');
    if (exito) {
      mostrarSnackbar('Cita cancelada.', TipoSnackbar.exito);
    } else if (controller.errorMensaje.value.isNotEmpty) {
      mostrarSnackbar(controller.errorMensaje.value, TipoSnackbar.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final CitaController controller = Get.put(CitaController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis citas'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: ColoresApp.azulOscuro,
        tooltip: 'Agendar cita',
        onPressed: () => Get.to(() => const AgendarCitaView()),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: UidBuilder(
        builder: (context, uid) =>
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          key: ValueKey(_intento),
          stream: FirebaseFirestore.instance
              .collection('citas')
              .where('clienteId', isEqualTo: uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('No se pudo conectar con el servidor.'),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => setState(() => _intento++),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              );
            }

            final List<CitaModel> citas = (snapshot.data?.docs ?? [])
                .map((d) => CitaModel.fromJson(d.data()))
                .toList()
              ..sort((a, b) {
                final int porFecha = a.fecha.compareTo(b.fecha);
                return porFecha != 0 ? porFecha : a.hora.compareTo(b.hora);
              });

            if (citas.isEmpty) {
              return const Center(
                  child: Text('Todavía no tienes citas agendadas.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: citas.length,
              itemBuilder: (context, index) {
                final CitaModel cita = citas[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: Chip(
                      label: Text(etiquetaEstadoCita(cita.estado),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 11)),
                      backgroundColor: _colorEstado(cita.estado),
                    ),
                    title: Text(cita.servicioNombre,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                      '${cita.vehiculo} · ${cita.placa}\n${formatearFecha(cita.fecha)} · ${cita.hora}',
                    ),
                    isThreeLine: true,
                    trailing: cita.estado == 'pendiente'
                        ? IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            tooltip: 'Cancelar',
                            onPressed: () =>
                                _cancelar(context, controller, cita.id),
                          )
                        : null,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
