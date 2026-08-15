import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/vehiculo_controller.dart';
import '../../Models/vehiculo_model.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';

Color _colorEstado(String estado) {
  switch (estado) {
    case EstadosVehiculo.enEspera:
      return Colors.amber.shade700;
    case EstadosVehiculo.enProceso:
      return Colors.blue;
    case EstadosVehiculo.listo:
      return Colors.green;
    default:
      return Colors.grey;
  }
}

String _etiquetaEstado(String estado) {
  switch (estado) {
    case EstadosVehiculo.enEspera:
      return 'Vehículo registrado';
    case EstadosVehiculo.enProceso:
      return 'En proceso';
    case EstadosVehiculo.listo:
      return 'Listo';
    default:
      return estado;
  }
}

class ActualizarEstadoView extends StatefulWidget {
  final bool soloInformacion;

  const ActualizarEstadoView({super.key, this.soloInformacion = false});

  @override
  State<ActualizarEstadoView> createState() => _ActualizarEstadoViewState();
}

class _ActualizarEstadoViewState extends State<ActualizarEstadoView> {
  final VehiculoController vehiculoController = Get.put(VehiculoController());

  static const String _coleccionVehiculos = 'vehiculos';
  static const String _coleccionUsuarios = 'usuarios';

  String? _idAccionando;
  String _placaBuscada = '';

  // Es late final; cambiar _idAccionando no re-suscribe el stream.
  late final Stream<List<VehiculoModel>> _streamTodosLosVehiculos = FirebaseFirestore.instance
      .collection(_coleccionVehiculos)
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => VehiculoModel.fromJson(doc.data())).toList());

  Future<String> _nombreCliente(String clienteId) async {
    if (clienteId.isEmpty) return 'Cliente desconocido';
    try {
      final doc = await FirebaseFirestore.instance.collection(_coleccionUsuarios).doc(clienteId).get();
      return doc.data()?['nombre'] as String? ?? 'Cliente desconocido';
    } catch (_) {
      return 'Cliente desconocido';
    }
  }

  Future<void> _cambiarEstado(VehiculoModel vehiculo, String nuevoEstado) async {
    final bool confirmado = await mostrarDialogoConfirmacion(
      'Cambiar a "${_etiquetaEstado(nuevoEstado)}"',
      '${vehiculo.marca} ${vehiculo.modelo} · ${vehiculo.placa}',
    );
    if (!confirmado) return;

    setState(() => _idAccionando = vehiculo.id);
    final bool exito = await vehiculoController.actualizarEstado(vehiculo.id, nuevoEstado);
    if (!mounted) return;
    setState(() => _idAccionando = null);

    if (exito) {
      mostrarSnackbar('Estado actualizado.', TipoSnackbar.exito);
    } else if (vehiculoController.errorMensaje.value.isNotEmpty) {
      mostrarSnackbar(vehiculoController.errorMensaje.value, TipoSnackbar.error);
    }
  }

  Widget _buscador() => Padding(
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
      );

  @override
  Widget build(BuildContext context) {
    if (widget.soloInformacion) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Vehículos'),
          centerTitle: true,
          backgroundColor: ColoresApp.azulOscuro,
          foregroundColor: ColoresApp.blanco,
        ),
        body: StreamBuilder<List<VehiculoModel>>(
          stream: _streamTodosLosVehiculos,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(MensajesError.servidorNoDisponible, textAlign: TextAlign.center),
                ),
              );
            }

            List<VehiculoModel> todos = snapshot.data ?? [];
            final String placaBuscada = _placaBuscada.trim().toUpperCase();
            if (placaBuscada.isNotEmpty) {
              todos = todos.where((v) => v.placa.toUpperCase().contains(placaBuscada)).toList();
            }

            return Column(
              children: [
                _buscador(),
                Expanded(child: _lista(todos)),
              ],
            );
          },
        ),
      );
    }

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Actualizar estado'),
          centerTitle: true,
          backgroundColor: ColoresApp.azulOscuro,
          foregroundColor: ColoresApp.blanco,
          bottom: TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              const Tab(text: 'Todos'),
              Tab(text: _etiquetaEstado(EstadosVehiculo.enEspera)),
              const Tab(text: 'En proceso'),
              const Tab(text: 'Listo'),
            ],
          ),
        ),
        body: StreamBuilder<List<VehiculoModel>>(
          stream: _streamTodosLosVehiculos,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(MensajesError.servidorNoDisponible, textAlign: TextAlign.center),
                ),
              );
            }

            List<VehiculoModel> todos = snapshot.data ?? [];
            final String placaBuscada = _placaBuscada.trim().toUpperCase();
            if (placaBuscada.isNotEmpty) {
              todos = todos.where((v) => v.placa.toUpperCase().contains(placaBuscada)).toList();
            }
            final List<VehiculoModel> enEspera =
                todos.where((v) => v.estado == EstadosVehiculo.enEspera).toList();
            final List<VehiculoModel> enProceso =
                todos.where((v) => v.estado == EstadosVehiculo.enProceso).toList();
            final List<VehiculoModel> listos =
                todos.where((v) => v.estado == EstadosVehiculo.listo).toList();

            return Column(
              children: [
                _buscador(),
                Expanded(
                  child: TabBarView(
                    children: [
                      _lista(todos),
                      _lista(enEspera),
                      _lista(enProceso),
                      _lista(listos),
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

  Widget _lista(List<VehiculoModel> vehiculos) {
    if (vehiculos.isEmpty) {
      return Center(
        child: Text('No hay vehículos aquí.', style: TextStyle(color: Colors.grey.shade600)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: vehiculos.length,
      itemBuilder: (context, index) {
        final VehiculoModel vehiculo = vehiculos[index];
        return _TarjetaVehiculo(
          vehiculo: vehiculo,
          accionando: _idAccionando == vehiculo.id,
          nombreCliente: _nombreCliente(vehiculo.clienteId),
          onCambiarEstado: widget.soloInformacion ? null : (nuevoEstado) => _cambiarEstado(vehiculo, nuevoEstado),
        );
      },
    );
  }
}

class _TarjetaVehiculo extends StatelessWidget {
  final VehiculoModel vehiculo;
  final bool accionando;
  final Future<String> nombreCliente;
  // null en la web: solo consulta, sin botones.
  final void Function(String nuevoEstado)? onCambiarEstado;

  const _TarjetaVehiculo({
    required this.vehiculo,
    required this.accionando,
    required this.nombreCliente,
    required this.onCambiarEstado,
  });

  static const List<String> _todosLosEstados = [
    EstadosVehiculo.enEspera,
    EstadosVehiculo.enProceso,
    EstadosVehiculo.listo,
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    '${vehiculo.marca} ${vehiculo.modelo}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(
                    _etiquetaEstado(vehiculo.estado),
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: _colorEstado(vehiculo.estado),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),

            const SizedBox(height: 6),

            Row(
              children: [
                Icon(Icons.pin_outlined, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(vehiculo.placa, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
              ],
            ),

            const SizedBox(height: 4),

            FutureBuilder<String>(
              future: nombreCliente,
              builder: (context, snapshot) {
                final String nombre = snapshot.data ?? 'Cargando cliente…';
                return Row(
                  children: [
                    Icon(Icons.person_outline, size: 16, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(nombre, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                    ),
                  ],
                );
              },
            ),

            if (onCambiarEstado != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final estado in _todosLosEstados)
                    if (estado != vehiculo.estado)
                      OutlinedButton.icon(
                        onPressed: accionando ? null : () => onCambiarEstado!(estado),
                        style: OutlinedButton.styleFrom(foregroundColor: _colorEstado(estado)),
                        icon: (accionando)
                            ? SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(strokeWidth: 2, color: _colorEstado(estado)),
                              )
                            : const Icon(Icons.arrow_forward, size: 16),
                        label: Text(_etiquetaEstado(estado)),
                      ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
