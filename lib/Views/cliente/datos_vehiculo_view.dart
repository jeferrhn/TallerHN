import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Models/vehiculo_model.dart';
import '../../Utils/constantes.dart';
import 'agregar_vehiculo_view.dart';

class DatosVehiculoView extends StatefulWidget {
  final String vehiculoId;
  final bool mostrarAgregar;

  const DatosVehiculoView(
      {super.key, required this.vehiculoId, this.mostrarAgregar = false});

  @override
  State<DatosVehiculoView> createState() => _DatosVehiculoViewState();
}

class _DatosVehiculoViewState extends State<DatosVehiculoView> {
  // Sube en cada "Reintentar": fuerza una consulta nueva a Firestore.
  int _intento = 0;

  Stream<VehiculoModel?> get _streamVehiculo => FirebaseFirestore.instance
      .collection('vehiculos')
      .doc(widget.vehiculoId)
      .snapshots()
      .map((doc) => doc.exists ? VehiculoModel.fromJson(doc.data()!) : null);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi vehículo'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      floatingActionButton: widget.mostrarAgregar
          ? FloatingActionButton(
              backgroundColor: ColoresApp.azulOscuro,
              tooltip: 'Agregar vehículo',
              onPressed: () => Get.to(() => const AgregarVehiculoView()),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      body: StreamBuilder<VehiculoModel?>(
        key: ValueKey(_intento),
        stream: _streamVehiculo,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            // ignore: avoid_print
            print(
                'Error leyendo el vehículo ${widget.vehiculoId}: ${snapshot.error}');
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudo conectar con el servidor.'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => setState(() => _intento++),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final VehiculoModel? vehiculo = snapshot.data;
          if (vehiculo == null) {
            return const Center(child: Text('Este vehículo ya no existe.'));
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Icon(Icons.directions_car,
                      size: 72, color: ColoresApp.azulOscuro),
                ),
                const SizedBox(height: 16),
                Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${vehiculo.marca} ${vehiculo.modelo} (${vehiculo.anno})',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        _filaDato(Icons.pin_outlined, 'Placa', vehiculo.placa),
                        _filaDato(
                            Icons.palette_outlined, 'Color', vehiculo.color),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _filaDato(IconData icono, String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 6),
          Text('$etiqueta: ',
              style: TextStyle(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                  fontSize: 14)),
          Expanded(
              child: Text(valor,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 14))),
        ],
      ),
    );
  }
}
