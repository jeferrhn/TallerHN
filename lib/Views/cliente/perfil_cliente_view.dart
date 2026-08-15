import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/auth_controller.dart';
import '../../Models/usuario_model.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';

class PerfilClienteView extends StatefulWidget {
  const PerfilClienteView({super.key});
  @override
  State<PerfilClienteView> createState() => _PerfilClienteViewState();
}

class _PerfilClienteViewState extends State<PerfilClienteView> {
  final AuthController authController = Get.put(AuthController());
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _telefonoController = TextEditingController();
  bool _editando = false;

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    final bool exito = await authController.actualizarPerfil(
        _nombreController.text, _telefonoController.text);
    if (!mounted) return;
    if (exito) {
      setState(() => _editando = false);
      mostrarSnackbar('Perfil actualizado.', TipoSnackbar.exito);
    } else if (authController.errorMensaje.value.isNotEmpty) {
      mostrarSnackbar(authController.errorMensaje.value, TipoSnackbar.error);
    }
  }

  String _rol(String r) =>
      r == Roles.taller ? 'Taller' : (r == Roles.admin ? 'Admin' : 'Cliente');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Mi perfil'),
          centerTitle: true,
          backgroundColor: ColoresApp.azulOscuro,
          foregroundColor: ColoresApp.blanco),
      body: UidBuilder(
        builder: (context, uid) =>
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('usuarios')
              .doc(uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return const Center(child: CircularProgressIndicator());
            if (!snapshot.hasData || !snapshot.data!.exists)
              return const Center(child: Text('No se pudo cargar tu perfil.'));
            final UsuarioModel usuario =
                UsuarioModel.fromJson(snapshot.data!.data()!);
            if (!_editando) {
              _nombreController.text = usuario.nombre;
              _telefonoController.text = usuario.telefono;
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: Text(usuario.correo)),
                    ListTile(
                        leading: const Icon(Icons.badge_outlined),
                        title: Text(_rol(usuario.rol))),
                    const SizedBox(height: 8),
                    TextFormField(
                        controller: _nombreController,
                        enabled: _editando,
                        decoration: const InputDecoration(
                            labelText: 'Nombre completo',
                            border: OutlineInputBorder()),
                        validator: (v) => (v == null || v.trim().length < 3)
                            ? 'Ingresa tu nombre completo'
                            : null),
                    const SizedBox(height: 12),
                    TextFormField(
                        controller: _telefonoController,
                        enabled: _editando,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                            labelText: 'Teléfono',
                            border: OutlineInputBorder()),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Ingresa tu teléfono'
                            : null),
                    const SizedBox(height: 16),
                    Obx(() => ElevatedButton(
                          onPressed: authController.cargando.value
                              ? null
                              : () => _editando
                                  ? _guardar()
                                  : setState(() => _editando = true),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: ColoresApp.azulOscuro,
                              foregroundColor: ColoresApp.blanco),
                          child: Text(
                              _editando ? 'Guardar cambios' : 'Editar perfil'),
                        )),
                    if (_editando)
                      TextButton(
                          onPressed: () => setState(() => _editando = false),
                          child: const Text('Cancelar')),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: () => authController.cerrarSesion(),
                      icon: const Icon(Icons.logout, color: Colors.red),
                      label: const Text('Cerrar sesión',
                          style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
