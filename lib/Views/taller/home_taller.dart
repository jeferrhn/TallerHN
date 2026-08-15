import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/auth_controller.dart';
import '../../Utils/constantes.dart';
import 'actualizar_estado_view.dart';
import 'admin_servicios_view.dart';
import 'gestionar_citas_view.dart';
import 'historial_taller_tab.dart';
import 'inicio_taller_view.dart';
import 'perfil_taller_view.dart';

const String _kColeccionCitas = 'citas';

class HomeTaller extends StatefulWidget {
  const HomeTaller({super.key});

  @override
  State<HomeTaller> createState() => _HomeTallerState();
}

class _HomeTallerState extends State<HomeTaller> {
  int _indiceActual = 0;

  final AuthController authController = Get.put(AuthController());
  late final Stream<int> _streamCitasPendientes = FirebaseFirestore.instance
      .collection(_kColeccionCitas)
      .where('estado', isEqualTo: 'pendiente')
      .snapshots()
      .map((snapshot) => snapshot.docs.length);

  static const List<_ItemNav> _items = [
    _ItemNav(icono: Icons.home_outlined, iconoActivo: Icons.home, etiqueta: 'Inicio'),
    _ItemNav(icono: Icons.event_outlined, iconoActivo: Icons.event, etiqueta: 'Citas del día'),
    _ItemNav(
      icono: Icons.directions_car_outlined,
      iconoActivo: Icons.directions_car,
      etiqueta: 'Vehículos',
    ),
    _ItemNav(icono: Icons.build_outlined, iconoActivo: Icons.build, etiqueta: 'Catálogo'),
    _ItemNav(icono: Icons.history_outlined, iconoActivo: Icons.history, etiqueta: 'Historial'),
  ];

  void _cambiarTab(int indice) => setState(() => _indiceActual = indice);

  @override
  Widget build(BuildContext context) {
    final List<Widget> pantallas = [
      const InicioTallerView(),
      const GestionarCitasView(),
      const ActualizarEstadoView(),
      const AdminServiciosView(),
      const HistorialTallerTab(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(index: _indiceActual, children: pantallas),
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.person_outline, color: ColoresApp.blanco),
                    tooltip: 'Mi perfil',
                    onPressed: () => Get.to(() => const PerfilTallerView()),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: ColoresApp.blanco),
                    tooltip: 'Cerrar sesión',
                    onPressed: () => authController.cerrarSesion(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: StreamBuilder<int>(
        stream: _streamCitasPendientes,
        builder: (context, snapshot) {
          final int pendientes = snapshot.data ?? 0;

          return BottomNavigationBar(
            currentIndex: _indiceActual,
            onTap: _cambiarTab,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: ColoresApp.azulOscuro,
            unselectedItemColor: Colors.grey,
            showUnselectedLabels: true,
            items: [
              for (int i = 0; i < _items.length; i++)
                BottomNavigationBarItem(
                  icon: _iconoConAnimacion(i, pendientes),
                  label: _items[i].etiqueta,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _iconoConAnimacion(int i, int pendientes) {
    final Icon icono = Icon(_indiceActual == i ? _items[i].iconoActivo : _items[i].icono);
    return (i == 1 && pendientes > 0) ? Badge.count(count: pendientes, child: icono) : icono;
  }
}

class _ItemNav {
  final IconData icono;
  final IconData iconoActivo;
  final String etiqueta;

  const _ItemNav({required this.icono, required this.iconoActivo, required this.etiqueta});
}
