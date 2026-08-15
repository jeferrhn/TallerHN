import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Models/vehiculo_model.dart';
import '../../Utils/constantes.dart';
import '../cliente/historial_view.dart';

const String _kColeccionVehiculos = 'vehiculos';

class HistorialTallerTab extends StatefulWidget {
  const HistorialTallerTab({super.key});

  @override
  State<HistorialTallerTab> createState() => _HistorialTallerTabState();
}

class _HistorialTallerTabState extends State<HistorialTallerTab> {
  String _placaBuscada = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial · elige un vehículo'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Buscar por placa',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
                suffixIcon: _placaBuscada.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _placaBuscada = ''),
                      ),
              ),
              textCapitalization: TextCapitalization.characters,
              onChanged: (valor) => setState(() => _placaBuscada = valor),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.collection(_kColeccionVehiculos).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(MensajesError.servidorNoDisponible, textAlign: TextAlign.center),
                    ),
                  );
                }

                List<VehiculoModel> vehiculos = (snapshot.data?.docs ?? [])
                    .map((doc) => VehiculoModel.fromJson(doc.data()))
                    .toList()
                  ..sort((a, b) => a.placa.compareTo(b.placa));

                final String placaBuscada = _placaBuscada.trim().toUpperCase();
                if (placaBuscada.isNotEmpty) {
                  vehiculos = vehiculos.where((v) => v.placa.toUpperCase().contains(placaBuscada)).toList();
                }

                if (vehiculos.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.history_toggle_off, size: 72, color: Colors.grey.shade400),
                          const SizedBox(height: 16),
                          Text(
                            placaBuscada.isEmpty
                                ? 'Todavía no hay vehículos registrados en el taller.'
                                : 'Ningún vehículo tiene esa placa.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 15, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: vehiculos.length,
                  itemBuilder: (context, index) {
                    final VehiculoModel vehiculo = vehiculos[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      child: ListTile(
                        leading: const Icon(Icons.directions_car, color: ColoresApp.azulOscuro),
                        title: Text('${vehiculo.marca} ${vehiculo.modelo}'),
                        subtitle: Text(vehiculo.placa),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Get.to(() => HistorialView(
                              vehiculoId: vehiculo.id,
                              tituloVehiculo: '${vehiculo.marca} ${vehiculo.modelo} · ${vehiculo.placa}',
                              mostrarAgregar: true,
                            )),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
