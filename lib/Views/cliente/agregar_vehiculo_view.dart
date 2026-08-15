import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/vehiculo_controller.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';
import '../../Utils/validadores.dart';

const List<String> _marcasVehiculo = [
  'Toyota',
  'Nissan',
  'Hyundai',
  'Kia',
  'Chevrolet',
  'Ford',
  'Mazda',
  'Honda',
  'Suzuki',
  'Otro',
];

class AgregarVehiculoView extends StatefulWidget {
  const AgregarVehiculoView({super.key});

  @override
  State<AgregarVehiculoView> createState() => _AgregarVehiculoViewState();
}

class _AgregarVehiculoViewState extends State<AgregarVehiculoView> {
  final VehiculoController _controller = Get.put(VehiculoController());
  final _formKey = GlobalKey<FormState>();
  final _modeloController = TextEditingController();
  final _placaController = TextEditingController();
  final _colorController = TextEditingController();
  final _annoController = TextEditingController(text: '${DateTime.now().year}');
  String? _marca;

  @override
  void dispose() {
    _modeloController.dispose();
    _placaController.dispose();
    _colorController.dispose();
    _annoController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_marca == null) {
      mostrarSnackbar('Selecciona la marca.', TipoSnackbar.error);
      return;
    }
    if (!_formKey.currentState!.validate()) {
      mostrarSnackbar(
          'Completa los campos marcados en rojo.', TipoSnackbar.error);
      return;
    }

    final bool exito = await _controller.registrarVehiculo(
      _placaController.text,
      _marca!,
      _modeloController.text,
      int.tryParse(_annoController.text) ?? DateTime.now().year,
      _colorController.text.trim().isEmpty
          ? 'Sin especificar'
          : _colorController.text,
    );
    if (!mounted) return;
    if (exito) {
      Get.back();
      mostrarSnackbar('Vehículo registrado.', TipoSnackbar.exito);
    } else if (_controller.errorMensaje.value.isNotEmpty) {
      mostrarSnackbar(_controller.errorMensaje.value, TipoSnackbar.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agregar vehículo'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      // No deja escribir hasta confirmar la sesión con el servidor.
      body: SafeArea(
        child: UidBuilder(
          builder: (context, uid) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _marca,
                    isExpanded: true,
                    decoration: const InputDecoration(
                        labelText: 'Marca', border: OutlineInputBorder()),
                    items: _marcasVehiculo
                        .map((m) => DropdownMenuItem(
                            value: m,
                            child: Text(m, overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: (v) => setState(() => _marca = v),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _modeloController,
                    decoration: const InputDecoration(
                        labelText: 'Modelo', border: OutlineInputBorder()),
                    validator: (v) => Validadores.requerido(v, 'el modelo'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _placaController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                        labelText: 'Placa',
                        hintText: 'Ej. HAB1234',
                        border: OutlineInputBorder()),
                    validator: Validadores.placa,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _annoController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Año', border: OutlineInputBorder()),
                    validator: Validadores.anno,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _colorController,
                    decoration: const InputDecoration(
                        labelText: 'Color (opcional)',
                        border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 24),
                  Obx(() => SizedBox(
                        height: 55,
                        child: ElevatedButton(
                          onPressed:
                              _controller.cargando.value ? null : _guardar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColoresApp.azulOscuro,
                            foregroundColor: ColoresApp.blanco,
                          ),
                          child: _controller.cargando.value
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2.5),
                                )
                              : const Text('Guardar',
                                  style: TextStyle(fontSize: 18)),
                        ),
                      )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
