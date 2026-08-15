import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

enum TipoSnackbar { exito, error, advertencia, info }

String formatearFecha(DateTime fecha) {
  try {
    return DateFormat("d 'de' MMMM 'de' y", 'es').format(fecha);
  } catch (e) {
    // ignore: avoid_print
    print('No se pudo formatear la fecha con locale "es", usando respaldo: $e');
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha.year}';
  }
}

String formatearHora(DateTime fecha) {
  try {
    return DateFormat('hh:mm a', 'es').format(fecha);
  } catch (e) {
    // ignore: avoid_print
    print('No se pudo formatear la hora con locale "es", usando respaldo: $e');
    final hora = fecha.hour.toString().padLeft(2, '0');
    final minuto = fecha.minute.toString().padLeft(2, '0');
    return '$hora:$minuto';
  }
}

String etiquetaEstadoCita(String estado) {
  switch (estado) {
    case 'pendiente':
      return 'Pendiente';
    case 'confirmada':
      return 'Confirmado';
    case 'en_proceso':
      return 'En proceso';
    case 'completada':
      return 'Listo';
    case 'cancelada':
      return 'Cancelada';
    default:
      return estado;
  }
}

// Se reconstruye si la sesión cambia, evita "sesión expirada" falsa.
class UidBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, String uid) builder;

  const UidBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        final String? uid = snapshot.data?.uid;
        if (uid == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return builder(context, uid);
      },
    );
  }
}

void mostrarSnackbar(String mensaje, TipoSnackbar tipo) {
  late final String titulo;
  late final Color colorFondo;
  late final IconData icono;

  switch (tipo) {
    case TipoSnackbar.exito:
      titulo = 'Éxito';
      colorFondo = Colors.green;
      icono = Icons.check_circle_outline;
      break;
    case TipoSnackbar.error:
      titulo = 'Error';
      colorFondo = Colors.red;
      icono = Icons.error_outline;
      break;
    case TipoSnackbar.advertencia:
      titulo = 'Atención';
      colorFondo = Colors.orange;
      icono = Icons.warning_amber_outlined;
      break;
    case TipoSnackbar.info:
      titulo = 'Información';
      colorFondo = Colors.blue;
      icono = Icons.info_outline;
      break;
  }

  Get.snackbar(
    titulo,
    mensaje,
    backgroundColor: colorFondo,
    colorText: Colors.white,
    icon: Icon(icono, color: Colors.white),
    snackPosition: SnackPosition.BOTTOM,
    margin: const EdgeInsets.all(12),
    borderRadius: 10,
    duration: const Duration(seconds: 3),
  );
}

Future<bool> mostrarDialogoConfirmacion(String titulo, String mensaje) async {
  final bool? confirmado = await Get.dialog<bool>(
    AlertDialog(
      title: Text(titulo),
      content: Text(mensaje),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () => Get.back(result: true),
          child: const Text('Confirmar'),
        ),
      ],
    ),
  );
  return confirmado ?? false;
}
