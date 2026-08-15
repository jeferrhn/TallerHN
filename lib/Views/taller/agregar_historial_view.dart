import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/historial_controller.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';

class AgregarHistorialView extends StatefulWidget {
  final String vehiculoId;
  final String? tituloVehiculo;

  const AgregarHistorialView({super.key, required this.vehiculoId, this.tituloVehiculo});

  @override
  State<AgregarHistorialView> createState() => _AgregarHistorialViewState();
}

class _AgregarHistorialViewState extends State<AgregarHistorialView> {
  final HistorialController controller = Get.put(HistorialController());
  final _formKey = GlobalKey<FormState>();
  final _servicioController = TextEditingController();
  final _kilometrajeController = TextEditingController();
  final _costoController = TextEditingController();
  final _proximoServicioController = TextEditingController();
  final _proximoKilometrajeController = TextEditingController();

  DateTime? _proximaFecha;

  Future<void> _elegirProximaFecha() async {
    final DateTime hoy = DateTime.now();
    final DateTime? seleccionada = await showDatePicker(
      context: context,
      initialDate: _proximaFecha ?? hoy.add(const Duration(days: 90)),
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 365 * 2)),
    );
    if (seleccionada != null) setState(() => _proximaFecha = seleccionada);
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final Map<String, dynamic> datos = {
      'servicio': _servicioController.text.trim(),
      'kilometraje': double.parse(_kilometrajeController.text.trim()),
      'costo': double.parse(_costoController.text.trim()),
    };
    if (_proximoServicioController.text.trim().isNotEmpty) {
      datos['proximoServicio'] = _proximoServicioController.text.trim();
    }
    if (_proximoKilometrajeController.text.trim().isNotEmpty) {
      datos['proximoKilometraje'] = double.tryParse(_proximoKilometrajeController.text.trim()) ?? 0;
    }
    if (_proximaFecha != null) {
      datos['proximaFecha'] = _proximaFecha;
    }

    final bool exito = await controller.agregarRegistro(widget.vehiculoId, datos);
    if (!exito || !mounted) return;

    Get.back();
    mostrarSnackbar('Registro agregado al historial.', TipoSnackbar.exito);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tituloVehiculo ?? 'Agregar al historial'),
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
                TextFormField(
                  controller: _servicioController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Servicio realizado', border: OutlineInputBorder()),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Describe el servicio realizado' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _kilometrajeController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'Kilometraje actual', suffixText: 'km', border: OutlineInputBorder()),
                  validator: (v) => (double.tryParse(v ?? '') == null) ? 'Ingresa un kilometraje válido' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _costoController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration:
                      const InputDecoration(labelText: 'Costo del servicio', prefixText: 'L ', border: OutlineInputBorder()),
                  validator: (v) => ((double.tryParse(v ?? '') ?? 0) <= 0) ? 'Ingresa un costo válido' : null,
                ),
                const SizedBox(height: 24),

                const Text('Próximo servicio recomendado (opcional)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),

                TextFormField(
                  controller: _proximoServicioController,
                  decoration: const InputDecoration(
                      labelText: 'Descripción (ej. "Cambio de aceite")', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _proximoKilometrajeController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                      labelText: 'Kilometraje del próximo servicio', suffixText: 'km', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),

                InkWell(
                  onTap: _elegirProximaFecha,
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Fecha estimada', border: OutlineInputBorder()),
                    child: Text(_proximaFecha != null ? formatearFecha(_proximaFecha!) : 'Sin definir'),
                  ),
                ),
                const SizedBox(height: 16),

                Obx(() {
                  final String error = controller.errorMensaje.value;
                  if (error.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
                  );
                }),

                Obx(() => ElevatedButton(
                      onPressed: controller.cargando.value ? null : _guardar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColoresApp.azulOscuro,
                        foregroundColor: ColoresApp.blanco,
                        minimumSize: const Size.fromHeight(55),
                      ),
                      child: controller.cargando.value
                          ? const SizedBox(
                              width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white))
                          : const Text('Guardar registro', style: TextStyle(fontSize: 18)),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
