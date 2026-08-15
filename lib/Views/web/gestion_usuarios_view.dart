import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controllers/auth_controller.dart';
import '../../Models/usuario_model.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';

const String _kColeccionUsuarios = 'usuarios';

class GestionUsuariosView extends StatelessWidget {
  const GestionUsuariosView({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.put(AuthController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de usuarios'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      body: UidBuilder(
        builder: (context, uidPropio) =>
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection(_kColeccionUsuarios)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(MensajesError.servidorNoDisponible,
                      textAlign: TextAlign.center),
                ),
              );
            }

            final List<UsuarioModel> usuarios = (snapshot.data?.docs ?? [])
                .map((doc) => UsuarioModel.fromJson(doc.data()))
                .toList()
              ..sort((a, b) =>
                  a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()));

            if (usuarios.isEmpty) {
              return const Center(child: Text('No hay usuarios registrados.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: usuarios.length,
              itemBuilder: (context, index) {
                final UsuarioModel usuario = usuarios[index];
                return _TarjetaUsuario(
                  usuario: usuario,
                  esUsuarioPropio: usuario.uid == uidPropio,
                  authController: authController,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _TarjetaUsuario extends StatelessWidget {
  final UsuarioModel usuario;
  final bool esUsuarioPropio;
  final AuthController authController;

  const _TarjetaUsuario({
    required this.usuario,
    required this.esUsuarioPropio,
    required this.authController,
  });

  Color _colorRol(String rol) {
    switch (rol) {
      case Roles.admin:
        return Colors.purple;
      case Roles.taller:
        return Colors.indigo;
      default:
        return Colors.teal;
    }
  }

  Future<void> _cambiarRol(String nuevoRol) async {
    if (nuevoRol == usuario.rol) return;
    final bool confirmado = await mostrarDialogoConfirmacion(
      'Cambiar rol',
      '¿Cambiar el rol de "${usuario.nombre}" a "$nuevoRol"?',
    );
    if (!confirmado) return;

    final bool exito =
        await authController.cambiarRolUsuario(usuario.uid, nuevoRol);
    if (exito) {
      mostrarSnackbar('Rol actualizado.', TipoSnackbar.exito);
    } else if (authController.errorMensaje.value.isNotEmpty) {
      mostrarSnackbar(authController.errorMensaje.value, TipoSnackbar.error);
    }
  }

  Future<void> _cambiarActivo(bool nuevoValor) async {
    final bool exito =
        await authController.cambiarActivoUsuario(usuario.uid, nuevoValor);
    if (exito) {
      mostrarSnackbar(nuevoValor ? 'Cuenta activada.' : 'Cuenta desactivada.',
          TipoSnackbar.exito);
    } else if (authController.errorMensaje.value.isNotEmpty) {
      mostrarSnackbar(authController.errorMensaje.value, TipoSnackbar.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: _colorRol(usuario.rol).withValues(alpha: 0.15),
              child: Icon(Icons.person, color: _colorRol(usuario.rol)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    usuario.nombre.isEmpty ? '(sin nombre)' : usuario.nombre,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(usuario.correo,
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  if (esUsuarioPropio)
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'Esta es tu cuenta — no puedes cambiar tu propio rol aquí.',
                        style: TextStyle(fontSize: 11, color: Colors.orange),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (esUsuarioPropio)
              Chip(label: Text(usuario.rol))
            else
              DropdownButton<String>(
                value: usuario.rol,
                underline: const SizedBox.shrink(),
                // Texto negro a propósito; no cambia con el tema.
                items: const [
                  DropdownMenuItem(
                      value: Roles.cliente,
                      child: Text('cliente',
                          style: TextStyle(color: Colors.black87))),
                  DropdownMenuItem(
                      value: Roles.taller,
                      child: Text('taller',
                          style: TextStyle(color: Colors.black87))),
                  DropdownMenuItem(
                      value: Roles.admin,
                      child: Text('admin',
                          style: TextStyle(color: Colors.black87))),
                ],
                onChanged: (nuevoRol) {
                  if (nuevoRol != null) _cambiarRol(nuevoRol);
                },
              ),
            const SizedBox(width: 8),
            Switch(
              value: usuario.activo,
              onChanged:
                  esUsuarioPropio ? null : (valor) => _cambiarActivo(valor),
            ),
          ],
        ),
      ),
    );
  }
}
