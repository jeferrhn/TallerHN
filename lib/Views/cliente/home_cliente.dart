import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/auth_controller.dart';
import '../../Models/vehiculo_model.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';
import 'agregar_vehiculo_view.dart';
import 'catalogo_view.dart';
import 'datos_vehiculo_view.dart';
import 'historial_view.dart';
import 'inicio_cliente_view.dart';
import 'mis_citas_view.dart';
import 'perfil_cliente_view.dart';

const String _kColeccionVehiculos = 'vehiculos';

class HomeCliente extends StatefulWidget {
  const HomeCliente({super.key});

  @override
  State<HomeCliente> createState() => _HomeClienteState();
}

class _HomeClienteState extends State<HomeCliente> {
  int _indiceActual = 0;

  final AuthController authController = Get.put(AuthController());

  // Solo construye pestañas visitadas; evita abrir todos los listeners.
  final Set<int> _pestanasVisitadas = {0};

  static const List<_ItemNav> _items = [
    _ItemNav(
        icono: Icons.home_outlined,
        iconoActivo: Icons.home,
        etiqueta: 'Inicio'),
    _ItemNav(
        icono: Icons.event_outlined,
        iconoActivo: Icons.event,
        etiqueta: 'Mis citas'),
    _ItemNav(
      icono: Icons.directions_car_outlined,
      iconoActivo: Icons.directions_car,
      etiqueta: 'Mi vehículo',
    ),
    _ItemNav(
        icono: Icons.history_outlined,
        iconoActivo: Icons.history,
        etiqueta: 'Historial'),
    _ItemNav(
        icono: Icons.build_outlined,
        iconoActivo: Icons.build,
        etiqueta: 'Servicios'),
  ];

  void _cambiarTab(int indice) {
    setState(() {
      _indiceActual = indice;
      _pestanasVisitadas.add(indice);
    });
  }

  @override
  Widget build(BuildContext context) {
    const List<Widget> todasLasPantallas = [
      InicioClienteView(),
      MisCitasView(),
      _MiVehiculoTab(),
      _HistorialTab(),
      CatalogoView(),
    ];

    final List<Widget> pantallas = [
      for (int i = 0; i < todasLasPantallas.length; i++)
        _pestanasVisitadas.contains(i)
            ? todasLasPantallas[i]
            : const SizedBox.shrink(),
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
                    icon: const Icon(Icons.person_outline,
                        color: ColoresApp.blanco),
                    tooltip: 'Mi perfil',
                    onPressed: () => Get.to(() => const PerfilClienteView()),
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
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceActual,
        onTap: _cambiarTab,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: ColoresApp.azulOscuro,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: [
          for (int i = 0; i < _items.length; i++)
            BottomNavigationBarItem(
              icon: Icon(
                  _indiceActual == i ? _items[i].iconoActivo : _items[i].icono),
              label: _items[i].etiqueta,
            ),
        ],
      ),
    );
  }
}

class _ItemNav {
  final IconData icono;
  final IconData iconoActivo;
  final String etiqueta;

  const _ItemNav(
      {required this.icono, required this.iconoActivo, required this.etiqueta});
}

// "Mi vehículo" e "Historial" comparten el mismo selector de vehículo.

class _MiVehiculoTab extends StatelessWidget {
  const _MiVehiculoTab();

  @override
  Widget build(BuildContext context) {
    return _SelectorDeVehiculo(
      tituloPantalla: 'Mi vehículo',
      mensajeVacio: 'Todavía no tienes vehículos registrados.',
      construirDestino: (vehiculo) =>
          DatosVehiculoView(vehiculoId: vehiculo.id, mostrarAgregar: true),
      mostrarAgregar: true,
      // Aquí solo elige el vehículo, no va a historial.
      mostrarFlecha: false,
    );
  }
}

class _HistorialTab extends StatelessWidget {
  const _HistorialTab();

  @override
  Widget build(BuildContext context) {
    return _SelectorDeVehiculo(
      tituloPantalla: 'Historial',
      mensajeVacio: 'Registra un vehículo para ver su historial de servicios.',
      construirDestino: (vehiculo) => HistorialView(
        vehiculoId: vehiculo.id,
        tituloVehiculo:
            '${vehiculo.marca} ${vehiculo.modelo} · ${vehiculo.placa}',
      ),
      mostrarFlecha: true,
    );
  }
}

class _SelectorDeVehiculo extends StatefulWidget {
  final String tituloPantalla;
  final String mensajeVacio;
  final Widget Function(VehiculoModel vehiculo) construirDestino;
  final bool mostrarAgregar;
  final bool mostrarFlecha;

  const _SelectorDeVehiculo({
    required this.tituloPantalla,
    required this.mensajeVacio,
    required this.construirDestino,
    this.mostrarAgregar = false,
    required this.mostrarFlecha,
  });

  @override
  State<_SelectorDeVehiculo> createState() => _SelectorDeVehiculoState();
}

class _SelectorDeVehiculoState extends State<_SelectorDeVehiculo> {
  // Sube en cada "Reintentar": fuerza una consulta nueva a Firestore.
  int _intento = 0;

  Widget? _fabAgregar() => widget.mostrarAgregar
      ? FloatingActionButton(
          backgroundColor: ColoresApp.azulOscuro,
          tooltip: 'Agregar vehículo',
          onPressed: () => Get.to(() => const AgregarVehiculoView()),
          child: const Icon(Icons.add, color: Colors.white),
        )
      : null;

  AppBar _appBar() => AppBar(
        title: Text(widget.tituloPantalla),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      );

  @override
  Widget build(BuildContext context) {
    return UidBuilder(
      builder: (context, uid) =>
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        key: ValueKey(_intento),
        stream: FirebaseFirestore.instance
            .collection(_kColeccionVehiculos)
            .where('clienteId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              appBar: _appBar(),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            // ignore: avoid_print
            print('Error leyendo vehículos del cliente: ${snapshot.error}');
            return Scaffold(
              appBar: _appBar(),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(MensajesError.servidorNoDisponible,
                          textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => setState(() => _intento++),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final List<VehiculoModel> vehiculos = (snapshot.data?.docs ?? [])
              .map((doc) => VehiculoModel.fromJson(doc.data()))
              .toList();

          if (vehiculos.isEmpty) {
            return Scaffold(
              appBar: _appBar(),
              floatingActionButton: _fabAgregar(),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.directions_car_outlined,
                          size: 72, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        widget.mensajeVacio,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w600),
                      ),
                      if (widget.mostrarAgregar) ...[
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: () =>
                              Get.to(() => const AgregarVehiculoView()),
                          icon: const Icon(Icons.add),
                          label: const Text('Agregar vehículo'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }

          // Con un solo vehículo, entra directo.
          if (vehiculos.length == 1) {
            return widget.construirDestino(vehiculos.first);
          }

          return Scaffold(
            appBar: _appBar(),
            floatingActionButton: _fabAgregar(),
            body: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: vehiculos.length,
              itemBuilder: (context, index) {
                final VehiculoModel vehiculo = vehiculos[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  child: ListTile(
                    leading: const Icon(Icons.directions_car,
                        color: ColoresApp.azulOscuro),
                    title: Text('${vehiculo.marca} ${vehiculo.modelo}'),
                    subtitle: Text(vehiculo.placa),
                    trailing: widget.mostrarFlecha
                        ? const Icon(Icons.chevron_right)
                        : null,
                    onTap: () =>
                        Get.to(() => widget.construirDestino(vehiculo)),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
