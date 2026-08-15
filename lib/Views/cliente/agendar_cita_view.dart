import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/cita_controller.dart';
import '../../Models/servicio_model.dart';
import '../../Models/vehiculo_model.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';
import 'agregar_vehiculo_view.dart';

class AgendarCitaView extends StatefulWidget {
  const AgendarCitaView({super.key});

  @override
  State<AgendarCitaView> createState() => _AgendarCitaViewState();
}

class _AgendarCitaViewState extends State<AgendarCitaView> {
  final CitaController controller = Get.put(CitaController());
  final _formKey = GlobalKey<FormState>();

  DateTime? _fecha;
  String? _hora;
  String? _servicioId;
  String? _servicioNombre;
  VehiculoModel? _vehiculo;

  late final List<String> _horas = _generarHoras();

  List<String> _generarHoras() {
    final List<String> horas = [];
    int minutos =
        HorarioTaller.horaInicio.hour * 60 + HorarioTaller.horaInicio.minute;
    final int fin =
        HorarioTaller.horaFin.hour * 60 + HorarioTaller.horaFin.minute;
    while (minutos <= fin) {
      horas.add(
          '${(minutos ~/ 60).toString().padLeft(2, '0')}:${(minutos % 60).toString().padLeft(2, '0')}');
      minutos += 30;
    }
    return horas;
  }

  // Citas solo desde mañana; nada se agenda para hoy.
  Future<void> _elegirFecha() async {
    final DateTime manana = DateTime.now().add(const Duration(days: 1));
    final DateTime? elegida = await showDatePicker(
      context: context,
      initialDate: manana,
      firstDate: manana,
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (elegida != null) setState(() => _fecha = elegida);
  }

  Future<void> _guardar() async {
    if (_fecha == null) {
      mostrarSnackbar('Selecciona una fecha.', TipoSnackbar.error);
      return;
    }
    if (_hora == null) {
      mostrarSnackbar('Selecciona una hora.', TipoSnackbar.error);
      return;
    }
    if (!_formKey.currentState!.validate() || _servicioId == null) {
      mostrarSnackbar('Selecciona un servicio.', TipoSnackbar.error);
      return;
    }
    if (_vehiculo == null) {
      mostrarSnackbar('Selecciona un vehículo.', TipoSnackbar.error);
      return;
    }

    final bool exito = await controller.agendarCita(
      '${_vehiculo!.marca} ${_vehiculo!.modelo}',
      _vehiculo!.placa,
      _fecha!,
      _hora!,
      _servicioId!,
      _servicioNombre!,
    );
    if (!mounted) return;
    if (exito) {
      Get.back();
      mostrarSnackbar('Cita agendada correctamente.', TipoSnackbar.exito);
    } else if (controller.errorMensaje.value.isNotEmpty) {
      mostrarSnackbar(controller.errorMensaje.value, TipoSnackbar.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agendar cita'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: _elegirFecha,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(_fecha == null
                      ? 'Selecciona la fecha'
                      : formatearFecha(_fecha!)),
                ),
                const SizedBox(height: 16),
                const Text('Selecciona la hora',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _horas
                      .map((h) => ChoiceChip(
                            label: Text(h),
                            selected: _hora == h,
                            onSelected: (_) => setState(() => _hora = h),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection('servicios')
                      .where('activo', isEqualTo: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    final List<ServicioModel> servicios =
                        (snapshot.data?.docs ?? [])
                            .map((d) => ServicioModel.fromJson(d.data()))
                            .toList();
                    return DropdownButtonFormField<String>(
                      initialValue: _servicioId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                          labelText: 'Servicio', border: OutlineInputBorder()),
                      items: servicios
                          .map((s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.nombre,
                                  overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (id) => setState(() {
                        _servicioId = id;
                        _servicioNombre =
                            servicios.firstWhere((s) => s.id == id).nombre;
                      }),
                      validator: (v) =>
                          v == null ? 'Selecciona un servicio' : null,
                    );
                  },
                ),
                const SizedBox(height: 16),
                _SelectorVehiculo(
                  vehiculoSeleccionado: _vehiculo,
                  onSeleccionar: (v) => setState(() => _vehiculo = v),
                ),
                const SizedBox(height: 24),
                Obx(() => ElevatedButton(
                      onPressed: controller.cargando.value ? null : _guardar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColoresApp.azulOscuro,
                        foregroundColor: ColoresApp.blanco,
                        minimumSize: const Size.fromHeight(55),
                      ),
                      child: controller.cargando.value
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  color: Colors.white))
                          : const Text('Agendar cita',
                              style: TextStyle(fontSize: 18)),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectorVehiculo extends StatelessWidget {
  final VehiculoModel? vehiculoSeleccionado;
  final ValueChanged<VehiculoModel?> onSeleccionar;

  const _SelectorVehiculo(
      {required this.vehiculoSeleccionado, required this.onSeleccionar});

  @override
  Widget build(BuildContext context) {
    return UidBuilder(
      builder: (context, uid) =>
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('vehiculos')
            .where('clienteId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final List<VehiculoModel> vehiculos = (snapshot.data?.docs ?? [])
              .map((d) => VehiculoModel.fromJson(d.data()))
              .toList();

          if (vehiculos.isEmpty) {
            return OutlinedButton.icon(
              onPressed: () => Get.to(() => const AgregarVehiculoView()),
              icon: const Icon(Icons.add),
              label: const Text('Registra tu vehículo primero'),
            );
          }

          return DropdownButtonFormField<String>(
            initialValue: vehiculoSeleccionado?.id,
            isExpanded: true,
            decoration: const InputDecoration(
                labelText: 'Vehículo', border: OutlineInputBorder()),
            items: vehiculos
                .map((v) => DropdownMenuItem(
                      value: v.id,
                      child: Text('${v.marca} ${v.modelo} · ${v.placa}',
                          overflow: TextOverflow.ellipsis),
                    ))
                .toList(),
            onChanged: (id) =>
                onSeleccionar(vehiculos.firstWhere((v) => v.id == id)),
            validator: (v) => v == null ? 'Selecciona un vehículo' : null,
          );
        },
      ),
    );
  }
}
