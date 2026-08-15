import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/cita_controller.dart';
import '../../Models/cita_model.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';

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

class GestionarCitasView extends StatefulWidget {
  const GestionarCitasView({super.key});

  @override
  State<GestionarCitasView> createState() => _GestionarCitasViewState();
}

class _GestionarCitasViewState extends State<GestionarCitasView> {
  final CitaController controller = Get.put(CitaController());
  DateTime _diaSeleccionado = DateTime.now();
  String _placaBuscada = '';

  Future<String> _nombreCliente(String clienteId) async {
    if (clienteId.isEmpty) return 'Cliente desconocido';
    try {
      final doc = await FirebaseFirestore.instance.collection('usuarios').doc(clienteId).get();
      return doc.data()?['nombre'] as String? ?? 'Cliente desconocido';
    } catch (_) {
      return 'Cliente desconocido';
    }
  }

  Future<void> _elegirDia() async {
    final DateTime? elegido = await showDatePicker(
      context: context,
      initialDate: _diaSeleccionado,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (elegido != null) setState(() => _diaSeleccionado = elegido);
  }

  Future<void> _cambiarEstado(CitaModel cita, String nuevoEstado, String titulo, String mensaje) async {
    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sí')),
        ],
      ),
    );
    if (confirmar != true) return;

    final bool exito = await controller.cambiarEstado(cita.id, nuevoEstado, cita: cita);
    if (exito) {
      mostrarSnackbar('Cita actualizada.', TipoSnackbar.exito);
    } else if (controller.errorMensaje.value.isNotEmpty) {
      mostrarSnackbar(controller.errorMensaje.value, TipoSnackbar.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Gestionar citas'),
          centerTitle: true,
          backgroundColor: ColoresApp.azulOscuro,
          foregroundColor: ColoresApp.blanco,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [Tab(text: 'Hoy'), Tab(text: 'Pendientes'), Tab(text: 'Todas')],
          ),
        ),
        body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('citas').snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return const Center(child: Text('No se pudo conectar con el servidor.'));
            }

            List<CitaModel> todas =
                (snapshot.data?.docs ?? []).map((d) => CitaModel.fromJson(d.data())).toList()
                  ..sort((a, b) {
                    final int porFecha = a.fecha.compareTo(b.fecha);
                    return porFecha != 0 ? porFecha : a.hora.compareTo(b.hora);
                  });

            final String placaBuscada = _placaBuscada.trim().toUpperCase();
            if (placaBuscada.isNotEmpty) {
              todas = todas.where((c) => c.placa.toUpperCase().contains(placaBuscada)).toList();
            }

            final List<CitaModel> deEsteDia = todas
                .where((c) =>
                    c.fecha.year == _diaSeleccionado.year &&
                    c.fecha.month == _diaSeleccionado.month &&
                    c.fecha.day == _diaSeleccionado.day)
                .toList();
            final List<CitaModel> pendientes = todas.where((c) => c.estado == 'pendiente').toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Buscar por placa',
                      prefixIcon: const Icon(Icons.search),
                      border: const OutlineInputBorder(),
                      isDense: true,
                      suffixIcon: _placaBuscada.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => setState(() => _placaBuscada = ''),
                            ),
                    ),
                    textCapitalization: TextCapitalization.characters,
                    onChanged: (valor) => setState(() => _placaBuscada = valor),
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: OutlinedButton.icon(
                              onPressed: _elegirDia,
                              icon: const Icon(Icons.calendar_today),
                              label: Text(formatearFecha(_diaSeleccionado)),
                            ),
                          ),
                          Expanded(child: _lista(deEsteDia, 'No hay citas este día.')),
                        ],
                      ),
                      _lista(pendientes, 'No hay citas pendientes.'),
                      _lista(todas, 'Todavía no hay citas.'),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Los datos llegan en tiempo real; jalar es visual.
  Future<void> _refrescar() => Future.delayed(const Duration(milliseconds: 600));

  Widget _lista(List<CitaModel> citas, String textoVacio) {
    if (citas.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refrescar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: 400,
              child: Center(child: Text(textoVacio)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refrescar,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: citas.length,
        itemBuilder: (context, index) {
          final CitaModel cita = citas[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FutureBuilder<String>(
                    future: _nombreCliente(cita.clienteId),
                    builder: (context, snap) =>
                        Text(snap.data ?? 'Cargando…', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  Text('${cita.servicioNombre} · ${cita.vehiculo} · ${cita.placa}'),
                  Text('${formatearFecha(cita.fecha)} · ${cita.hora}'),
                  const SizedBox(height: 4),
                  Chip(
                    label: Text(
                      etiquetaEstadoCita(cita.estado),
                      style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    backgroundColor: _colorEstado(cita.estado),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    visualDensity: VisualDensity.compact,
                  ),
                  // pendiente -> confirmada -> en_proceso -> completada.
                  if (cita.estado == 'pendiente')
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () =>
                              _cambiarEstado(cita, 'cancelada', 'Rechazar cita', '¿Rechazar esta cita?'),
                          child: const Text('Rechazar', style: TextStyle(color: Colors.red)),
                        ),
                        ElevatedButton(
                          onPressed: () => _cambiarEstado(
                              cita, 'confirmada', 'Confirmar cita', '¿Confirmar esta cita?'),
                          child: const Text('Confirmar'),
                        ),
                      ],
                    ),
                  if (cita.estado == 'confirmada')
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () =>
                              _cambiarEstado(cita, 'cancelada', 'Cancelar cita', '¿Cancelar esta cita?'),
                          child: const Text('Cancelar', style: TextStyle(color: Colors.red)),
                        ),
                        ElevatedButton(
                          onPressed: () => _cambiarEstado(cita, 'en_proceso', 'Iniciar servicio',
                              '¿Marcar esta cita como en proceso?'),
                          child: const Text('En proceso'),
                        ),
                      ],
                    ),
                  if (cita.estado == 'en_proceso')
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () =>
                              _cambiarEstado(cita, 'cancelada', 'Cancelar cita', '¿Cancelar esta cita?'),
                          child: const Text('Cancelar', style: TextStyle(color: Colors.red)),
                        ),
                        ElevatedButton(
                          onPressed: () => _cambiarEstado(
                              cita, 'completada', 'Marcar como listo', '¿Marcar esta cita como lista?'),
                          child: const Text('Listo'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
