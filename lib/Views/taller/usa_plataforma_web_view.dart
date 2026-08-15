import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/auth_controller.dart';
import '../../Utils/constantes.dart';

const String _kUrlPanelWeb = 'https://tallehn.web.app';

class UsaPlataformaWebView extends StatelessWidget {
  const UsaPlataformaWebView({super.key});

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
                const Icon(Icons.laptop_mac, size: 56, color: ColoresApp.azulOscuro),
                const SizedBox(height: 16),
                const Text(
                  'La gestión del taller es por la web',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Citas, vehículos, servicios, historial y reportes se manejan desde una computadora, en:',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700, height: 1.4),
                ),
                const SizedBox(height: 8),
                const SelectableText(
                  _kUrlPanelWeb,
                  style: TextStyle(fontWeight: FontWeight.bold, color: ColoresApp.azulOscuro),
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
