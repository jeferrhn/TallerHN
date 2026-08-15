import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../Controllers/auth_controller.dart';
import '../../Utils/constantes.dart';
import '../taller/actualizar_estado_view.dart';
import '../taller/admin_servicios_view.dart';
import '../taller/gestionar_citas_view.dart';
import '../taller/historial_taller_tab.dart';
import '../taller/inicio_taller_view.dart';
import 'gestion_usuarios_view.dart';
import 'reportes_view.dart';

class PanelWebShell extends StatefulWidget {
  const PanelWebShell({super.key});

  @override
  State<PanelWebShell> createState() => _PanelWebShellState();
}

class _PanelWebShellState extends State<PanelWebShell> {
  int _indiceActual = 0;

  final AuthController authController = Get.put(AuthController());
  late final bool _esAdmin = (GetStorage().read('rol') ?? '') == Roles.admin;

  late final List<_ItemPanel> _items = [
    _ItemPanel(
      icono: Icons.bar_chart_outlined,
      iconoActivo: Icons.bar_chart,
      etiqueta: 'Reportes',
      pantalla: const ReportesView(),
    ),
    _ItemPanel(
      icono: Icons.home_outlined,
      iconoActivo: Icons.home,
      etiqueta: 'Inicio',
      pantalla: const InicioTallerView(),
    ),
    _ItemPanel(
      icono: Icons.event_outlined,
      iconoActivo: Icons.event,
      etiqueta: 'Citas',
      pantalla: const GestionarCitasView(),
    ),
    _ItemPanel(
      icono: Icons.directions_car_outlined,
      iconoActivo: Icons.directions_car,
      etiqueta: 'Vehículos',
      pantalla: const ActualizarEstadoView(soloInformacion: true),
    ),
    _ItemPanel(
      icono: Icons.build_outlined,
      iconoActivo: Icons.build,
      etiqueta: 'Servicios',
      pantalla: const AdminServiciosView(),
    ),
    _ItemPanel(
      icono: Icons.history_outlined,
      iconoActivo: Icons.history,
      etiqueta: 'Historial',
      pantalla: const HistorialTallerTab(),
    ),
    if (_esAdmin)
      _ItemPanel(
        icono: Icons.admin_panel_settings_outlined,
        iconoActivo: Icons.admin_panel_settings,
        etiqueta: 'Usuarios',
        pantalla: const GestionUsuariosView(),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool railExtendido = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: railExtendido,
            minExtendedWidth: 200,
            selectedIndex: _indiceActual,
            onDestinationSelected: (indice) => setState(() => _indiceActual = indice),
            backgroundColor: Colors.grey.shade100,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Image.asset('assets/lottie/logo.png', width: 40, fit: BoxFit.contain),
            ),
            trailing: Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: IconButton(
                    icon: const Icon(Icons.logout, color: ColoresApp.azulOscuro),
                    tooltip: 'Cerrar sesión',
                    onPressed: () => authController.cerrarSesion(),
                  ),
                ),
              ),
            ),
            destinations: [
              for (final item in _items)
                NavigationRailDestination(
                  icon: Icon(item.icono),
                  selectedIcon: Icon(item.iconoActivo),
                  label: Text(item.etiqueta),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: IndexedStack(
              index: _indiceActual,
              children: [for (final item in _items) item.pantalla],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemPanel {
  final IconData icono;
  final IconData iconoActivo;
  final String etiqueta;
  final Widget pantalla;

  const _ItemPanel({
    required this.icono,
    required this.iconoActivo,
    required this.etiqueta,
    required this.pantalla,
  });
}
