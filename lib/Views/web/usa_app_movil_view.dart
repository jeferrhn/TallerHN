import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/auth_controller.dart';
import '../../Utils/constantes.dart';

class UsaAppMovilView extends StatelessWidget {
  const UsaAppMovilView({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.put(AuthController());

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/lottie/logo.png', width: 120, fit: BoxFit.contain),
                const SizedBox(height: 24),
                const Icon(Icons.phone_android, size: 56, color: ColoresApp.azulOscuro),
                const SizedBox(height: 16),
                const Text(
                  'Esta cuenta es de cliente',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Para agendar citas y ver el estado de tu vehículo, usa la app móvil de TallerHN. Esta plataforma web es solo para el taller.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700, height: 1.4),
                ),
                const SizedBox(height: 28),
                OutlinedButton.icon(
                  onPressed: () => authController.cerrarSesion(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Cerrar sesión'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
