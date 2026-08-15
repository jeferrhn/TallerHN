import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../Controllers/auth_controller.dart';
import '../../Utils/constantes.dart';
import '../../Utils/enrutador_rol.dart';
import '../../Utils/validadores.dart';
import 'registro_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthController authController = Get.put(AuthController());
  final _formKey = GlobalKey<FormState>();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _contrasenaVisible = false;

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  Future<void> _iniciarSesion() async {
    if (!_formKey.currentState!.validate()) return;

    final bool exito =
        await authController.loginConCorreo(_correoController.text, _contrasenaController.text);
    if (!exito || !mounted) return;

    final String rol = GetStorage().read('rol') ?? '';
    Get.offAll(() => pantallaSegunRol(rol));
  }

  Future<void> _mostrarDialogoRecuperar() async {
    final controller = TextEditingController(text: _correoController.text);
    final correo = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restablecer contraseña'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Correo electrónico'),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancelar')),
          TextButton(onPressed: () => Get.back(result: controller.text), child: const Text('Enviar')),
        ],
      ),
    );
    if (correo == null || correo.trim().isEmpty || !mounted) return;

    final bool exito = await authController.restablecerContrasena(correo);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(exito
          ? 'Revisa tu correo para restablecer la contraseña.'
          : authController.errorMensaje.value),
    ));
  }

  Future<void> _iniciarSesionConGoogle() async {
    final bool exito = await authController.loginConGoogle();
    if (!exito || !mounted) return;

    final String rol = GetStorage().read('rol') ?? '';
    Get.offAll(() => pantallaSegunRol(rol));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                Center(
                  child: Image.asset('assets/lottie/logo.png', width: 170, fit: BoxFit.contain),
                ),
                const SizedBox(height: 12),
                Text(
                  'Inicia sesión para continuar',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 16),
                ),
                const SizedBox(height: 32),

                TextFormField(
                  controller: _correoController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: Validadores.correo,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _contrasenaController,
                  obscureText: !_contrasenaVisible,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(_contrasenaVisible ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _contrasenaVisible = !_contrasenaVisible),
                    ),
                  ),
                  validator: Validadores.contrasena,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _mostrarDialogoRecuperar,
                    child: const Text('¿Olvidaste tu contraseña?'),
                  ),
                ),
                const SizedBox(height: 8),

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
                        onPressed: authController.cargando.value ? null : _iniciarSesion,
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
                            : const Text('Iniciar sesión', style: TextStyle(fontSize: 18)),
                      ),
                    )),
                const SizedBox(height: 16),

                Row(children: [
                  Expanded(child: Divider(color: Colors.grey.shade300)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('o', style: TextStyle(color: Colors.grey.shade600)),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade300)),
                ]),
                const SizedBox(height: 16),
                Obx(() => SizedBox(
                      height: 55,
                      child: OutlinedButton.icon(
                        onPressed: authController.cargando.value ? null : _iniciarSesionConGoogle,
                        icon: Image.asset('assets/lottie/google.png', width: 20, height: 20),
                        label: const Text('Continuar con Google'),
                      ),
                    )),
                const SizedBox(height: 16),

                TextButton(
                  onPressed: () => Get.to(() => const RegistroView()),
                  child: const Text('¿No tienes cuenta? Regístrate'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
