import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';
import '../taller/agregar_historial_view.dart';

DateTime? _comoFecha(dynamic valor) => valor is Timestamp ? valor.toDate() : null;

class HistorialView extends StatefulWidget {
  final String vehiculoId;
  final String? tituloVehiculo;
  final bool mostrarAgregar;

  const HistorialView({
    super.key,
    required this.vehiculoId,
    this.tituloVehiculo,
    this.mostrarAgregar = false,
  });

  @override
  State<HistorialView> createState() => _HistorialViewState();
}

class _HistorialViewState extends State<HistorialView> {
  bool _masRecientePrimero = true;

  String _servicioDe(Map<String, dynamic> r) => (r['servicio'] ?? r['descripcion'] ?? 'Servicio') as String;

  // Null si no hay costo guardado; así no se muestra nada.
  String? _costoDe(Map<String, dynamic> r) {
    final costo = r['costo'];
    return costo is num ? 'L ${costo.toStringAsFixed(2)}' : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tituloVehiculo ?? 'Historial de servicios'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      floatingActionButton: !widget.mostrarAgregar
          ? null
          : FloatingActionButton(
              backgroundColor: ColoresApp.azulOscuro,
              tooltip: 'Agregar al historial',
              onPressed: () => Get.to(() => AgregarHistorialView(
                    vehiculoId: widget.vehiculoId,
                    tituloVehiculo: widget.tituloVehiculo,
                  )),
              child: const Icon(Icons.add, color: Colors.white),
            ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream:
            FirebaseFirestore.instance.collection('historial').where('vehiculoId', isEqualTo: widget.vehiculoId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('No se pudo conectar con el servidor.'));
          }

          final List<Map<String, dynamic>> historial = (snapshot.data?.docs ?? []).map((d) => d.data()).toList()
            ..sort((a, b) {
              final DateTime fa = _comoFecha(a['fecha']) ?? DateTime.now();
              final DateTime fb = _comoFecha(b['fecha']) ?? DateTime.now();
              return _masRecientePrimero ? fb.compareTo(fa) : fa.compareTo(fb);
            });

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Text('Orden: '),
                    DropdownButton<bool>(
                      value: _masRecientePrimero,
                      items: const [
                        DropdownMenuItem(value: true, child: Text('Más reciente primero')),
                        DropdownMenuItem(value: false, child: Text('Más antiguo primero')),
                      ],
                      onChanged: (valor) => setState(() => _masRecientePrimero = valor ?? true),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: historial.isEmpty
                    ? const Center(child: Text('Todavía no hay historial de servicios.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: historial.length,
                        itemBuilder: (context, index) {
                          final Map<String, dynamic> registro = historial[index];
                          final DateTime fecha = _comoFecha(registro['fecha']) ?? DateTime.now();
                          final String? costo = _costoDe(registro);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: const Icon(Icons.build_circle_outlined, color: ColoresApp.azulOscuro),
                              title: Text(_servicioDe(registro), style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text('${formatearFecha(fecha)} · ${formatearHora(fecha)}'),
                              trailing: costo == null
                                  ? null
                                  : Text(costo,
                                      style:
                                          const TextStyle(color: ColoresApp.azulOscuro, fontWeight: FontWeight.bold)),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
