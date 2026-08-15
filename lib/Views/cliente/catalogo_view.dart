import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../Models/servicio_model.dart';
import '../../Utils/constantes.dart';

class CatalogoView extends StatelessWidget {
  const CatalogoView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de servicios'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream:
            FirebaseFirestore.instance.collection('servicios').where('activo', isEqualTo: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('No se pudo conectar con el servidor.'));
          }
          final servicios =
              (snapshot.data?.docs ?? []).map((d) => ServicioModel.fromJson(d.data())).toList();
          if (servicios.isEmpty) {
            return const Center(child: Text('Todavía no hay servicios disponibles.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: servicios.length,
            itemBuilder: (context, index) {
              final ServicioModel s = servicios[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: const Icon(Icons.build_outlined, color: ColoresApp.azulOscuro, size: 32),
                  title: Text(s.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${s.descripcion}\n${s.duracionEstimada} min'),
                  isThreeLine: true,
                  trailing: Text(
                    'L ${s.precio.toStringAsFixed(2)}',
                    style: const TextStyle(color: ColoresApp.azulOscuro, fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
