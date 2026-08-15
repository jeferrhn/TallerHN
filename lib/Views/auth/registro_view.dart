import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/auth_controller.dart';
import '../../Controllers/vehiculo_controller.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';
import '../../Utils/validadores.dart';
import 'login_view.dart';

const List<String> _marcasVehiculo = [
  'Toyota', 'Nissan', 'Hyundai', 'Kia', 'Chevrolet', 'Ford', 'Mazda', 'Honda', 'Suzuki', 'Otro',
];

// Todos entran como "cliente"; solo un admin cambia el rol después.
class RegistroView extends StatefulWidget {
  const RegistroView({super.key});

  @override
  State<RegistroView> createState() => _RegistroViewState();
}

class _RegistroViewState extends State<RegistroView> {
  final AuthController authController = Get.put(AuthController());
  final VehiculoController vehiculoController = Get.put(VehiculoController());
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _confirmarController = TextEditingController();
  final _modeloController = TextEditingController();
  final _placaController = TextEditingController();
  String? _marcaVehiculo;
  bool _contrasenaVisible = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _telefonoController.dispose();
    _contrasenaController.dispose();
    _confirmarController.dispose();
    _modeloController.dispose();
    _placaController.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;

    // Vehículo a medias: avisamos antes de perder datos.
    final bool algoDeVehiculo = _marcaVehiculo != null ||
        _modeloController.text.trim().isNotEmpty ||
        _placaController.text.trim().isNotEmpty;
    final bool datosVehiculoCompletos =
        _marcaVehiculo != null && _modeloController.text.trim().isNotEmpty && _placaController.text.trim().isNotEmpty;
    if (algoDeVehiculo && !datosVehiculoCompletos) {
      mostrarSnackbar('Completa marca, modelo y placa del vehículo, o deja los tres vacíos.', TipoSnackbar.error);
      return;
    }

    final bool exito = await authController.registrarUsuario(
      _nombreController.text,
      _correoController.text,
      _contrasenaController.text,
      _telefonoController.text,
    );
    if (!exito || !mounted) return;

    if (datosVehiculoCompletos) {
      await vehiculoController.registrarVehiculo(
        _placaController.text.trim(),
        _marcaVehiculo!,
        _modeloController.text.trim(),
        DateTime.now().year,
        'Sin especificar',
      );
      if (!mounted) return;
    }

    Get.off(() => const LoginView());
    mostrarSnackbar('Cuenta creada correctamente. Ahora inicia sesión.', TipoSnackbar.exito);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta'), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Image.asset('assets/lottie/logo.png', width: 130, fit: BoxFit.contain)),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre completo', border: OutlineInputBorder()),
                  validator: Validadores.nombre,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _correoController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Correo electrónico', border: OutlineInputBorder()),
                  validator: Validadores.correo,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _telefonoController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                      labelText: 'Teléfono', hintText: 'Ej. 9999-9999', border: OutlineInputBorder()),
                  validator: Validadores.telefono,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _contrasenaController,
                  obscureText: !_contrasenaVisible,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_contrasenaVisible ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _contrasenaVisible = !_contrasenaVisible),
                    ),
                  ),
                  validator: Validadores.contrasena,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _confirmarController,
                  obscureText: !_contrasenaVisible,
                  decoration: const InputDecoration(labelText: 'Confirmar contraseña', border: OutlineInputBorder()),
                  validator: (v) => Validadores.confirmarContrasena(v, _contrasenaController.text),
                ),
                const SizedBox(height: 24),

                Text('Información del vehículo (opcional)',
                    style: TextStyle(fontWeight: FontWeight.bold, color: ColoresApp.azulOscuro)),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: _marcaVehiculo,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Marca', border: OutlineInputBorder()),
                  items: _marcasVehiculo
                      .map((m) => DropdownMenuItem(value: m, child: Text(m, overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) => setState(() => _marcaVehiculo = v),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _modeloController,
                  decoration: const InputDecoration(labelText: 'Modelo', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _placaController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                      labelText: 'Placa', hintText: 'Ej. HAB1234', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 24),

                Obx(() {
                  final String error = authController.errorMensaje.value;
                  if (error.isEmpty) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child:
                        Text(error, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
                  );
                }),

                Obx(() => SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        onPressed: authController.cargando.value ? null : _registrar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColoresApp.azulOscuro,
                          foregroundColor: ColoresApp.blanco,
                        ),
                        child: authController.cargando.value
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Text('Crear cuenta', style: TextStyle(fontSize: 18)),
                      ),
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
