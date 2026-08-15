import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/servicio_controller.dart';
import '../../Models/servicio_model.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';

class AdminServiciosView extends StatelessWidget {
  const AdminServiciosView({super.key});

  void _abrirDialogo(BuildContext context, ServicioController controller) {
    final formKey = GlobalKey<FormState>();
    final nombreCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final precioCtrl = TextEditingController();
    final duracionCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuevo servicio'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                ),
                TextFormField(
                  controller: precioCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Precio (L)'),
                  validator: (v) => (double.tryParse(v ?? '') ?? 0) <= 0 ? 'Precio inválido' : null,
                ),
                TextFormField(
                  controller: duracionCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Duración (min)'),
                  validator: (v) => (int.tryParse(v ?? '') ?? 0) <= 0 ? 'Duración inválida' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final bool exito = await controller.agregarServicio(
                nombreCtrl.text,
                descCtrl.text,
                double.parse(precioCtrl.text),
                int.parse(duracionCtrl.text),
              );
              if (exito) {
                Get.back();
                mostrarSnackbar('Servicio agregado.', TipoSnackbar.exito);
              }
            },
            child: const Text('Agregar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ServicioController controller = Get.put(ServicioController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrar servicios'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirDialogo(context, controller),
        backgroundColor: ColoresApp.azulOscuro,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('servicios').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final servicios =
              (snapshot.data?.docs ?? []).map((d) => ServicioModel.fromJson(d.data())).toList();
          if (servicios.isEmpty) {
            return const Center(child: Text('No hay servicios registrados todavía.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: servicios.length,
            itemBuilder: (context, index) {
              final ServicioModel s = servicios[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(s.nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle:
                      Text('${s.descripcion}\nL ${s.precio.toStringAsFixed(2)} · ${s.duracionEstimada} min'),
                  isThreeLine: true,
                  trailing: s.activo
                      ? IconButton(
                          icon: const Icon(Icons.block, color: Colors.red),
                          tooltip: 'Desactivar',
                          onPressed: () async {
                            final bool exito = await controller.desactivarServicio(s.id);
                            if (exito) mostrarSnackbar('Servicio desactivado.', TipoSnackbar.exito);
                          },
                        )
                      : const Chip(label: Text('Inactivo')),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
