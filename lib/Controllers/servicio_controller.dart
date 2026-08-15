import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../Utils/constantes.dart';
import '../Utils/helper.dart';

class ServicioController extends GetxController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _coleccion = 'servicios';

  final RxBool cargando = false.obs;
  final RxString errorMensaje = ''.obs;

  Future<bool> agregarServicio(String nombre, String descripcion, double precio, int duracion) async {
    errorMensaje.value = '';
    final String rol = GetStorage().read('rol') ?? '';
    if (!Roles.esStaff(rol)) {
      errorMensaje.value = 'No tienes permiso para agregar servicios.';
      return false;
    }
    if (nombre.trim().isEmpty || descripcion.trim().isEmpty || precio <= 0 || duracion <= 0) {
      errorMensaje.value = 'Revisa los campos: precio y duración deben ser mayores a 0.';
      return false;
    }

    cargando.value = true;
    try {
      final doc = _db.collection(_coleccion).doc();
      await doc.set({
        'id': doc.id, 'nombre': nombre.trim(), 'descripcion': descripcion.trim(),
        'precio': precio, 'duracionEstimada': duracion, 'activo': true, 'fechaCreacion': DateTime.now(),
      });
      return true;
    } catch (e) {
      errorMensaje.value = MensajesError.generico;
      return false;
    } finally {
      cargando.value = false;
    }
  }

  // No lo borra, solo lo desactiva marcando activo en false.
  Future<bool> desactivarServicio(String id) async {
    final bool ok = await mostrarDialogoConfirmacion('Desactivar servicio', '¿Seguro que quieres desactivarlo?');
    if (!ok) return false;
    try {
      await _db.collection(_coleccion).doc(id).update({'activo': false});
      return true;
    } catch (e) {
      errorMensaje.value = MensajesError.generico;
      return false;
    }
  }
}
