import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../Utils/constantes.dart';
import 'notificaciones_controller.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GetStorage _storage = GetStorage();
  final RxBool cargando = false.obs;
  final RxString errorMensaje = ''.obs;

  static bool _googleSignInListo = false;
  Future<void> _asegurarGoogleSignIn() async {
    if (_googleSignInListo) return;
    await GoogleSignIn.instance.initialize();
    _googleSignInListo = true;
  }

  Future<bool> loginConCorreo(String correo, String contrasena) async {
    errorMensaje.value = ''; cargando.value = true;
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: correo.trim(), password: contrasena);
      final uid = cred.user?.uid; if (uid == null) return false;
      final doc = await _db.collection('usuarios').doc(uid).get();
      if (!doc.exists) { errorMensaje.value = 'No se encontró tu perfil.'; return false; }
      final datos = doc.data()!;
      await _storage.write('sesionActiva', true);
      await _storage.write('uid', uid);
      await _storage.write('rol', datos['rol'] ?? '');
      await _storage.write('nombre', datos['nombre'] ?? '');
      Get.put(NotificacionesController()).obtenerToken();
      return true;
    } catch (e) {
      errorMensaje.value = 'Correo o contraseña incorrectos.'; return false;
    } finally { cargando.value = false; }
  }

  Future<bool> registrarUsuario(String nombre, String correo, String contrasena, String telefono) async {
    errorMensaje.value = ''; cargando.value = true;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: correo.trim(), password: contrasena);
      final uid = cred.user?.uid; if (uid == null) return false;
      await _db.collection('usuarios').doc(uid).set({
        'uid': uid, 'id': uid, 'nombre': nombre.trim(), 'correo': correo.trim(),
        'rol': 'cliente', 'telefono': telefono.trim(), 'activo': true, 'fechaRegistro': DateTime.now(),
      });
      Get.put(NotificacionesController()).obtenerToken();
      return true;
    } catch (e) {
      errorMensaje.value = 'No se pudo registrar: revisa los datos.'; return false;
    } finally { cargando.value = false; }
  }

  Future<bool> loginConGoogle() async {
    errorMensaje.value = ''; cargando.value = true;
    try {
      await _asegurarGoogleSignIn();
      final GoogleSignInAccount cuenta = await GoogleSignIn.instance.authenticate();
      final String? idToken = cuenta.authentication.idToken;
      if (idToken == null) {
        errorMensaje.value = 'No se pudo conectar con el servidor. Intenta de nuevo.';
        return false;
      }
      final cred = await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
      final user = cred.user;
      if (user?.uid == null) return false;
      final uid = user!.uid;
      final ref = _db.collection('usuarios').doc(uid);
      final doc = await ref.get();
      final String nombre =
          (user.displayName?.trim().isNotEmpty ?? false) ? user.displayName!.trim() : (user.email ?? 'Usuario');
      final Map<String, dynamic> datos = doc.exists
          ? doc.data()!
          : {
              'uid': uid, 'id': uid, 'nombre': nombre,
              'correo': user.email ?? '', 'rol': 'cliente', 'telefono': '',
              'activo': true, 'fechaRegistro': DateTime.now(),
            };
      if (!doc.exists) await ref.set(datos);
      await _storage.write('sesionActiva', true);
      await _storage.write('uid', uid);
      await _storage.write('rol', datos['rol'] ?? '');
      await _storage.write('nombre', datos['nombre'] ?? '');
      Get.put(NotificacionesController()).obtenerToken();
      return true;
    } on GoogleSignInException catch (e) {
      // Cancelado por el usuario; no mostramos error.
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      // ignore: avoid_print
      print('Error en loginConGoogle: $e');
      errorMensaje.value = 'No se pudo conectar con el servidor. Intenta de nuevo.'; return false;
    } catch (e) {
      // ignore: avoid_print
      print('Error en loginConGoogle: $e');
      errorMensaje.value = 'No se pudo conectar con el servidor. Intenta de nuevo.'; return false;
    } finally { cargando.value = false; }
  }

  Future<bool> restablecerContrasena(String correo) async {
    errorMensaje.value = ''; cargando.value = true;
    try {
      await _auth.sendPasswordResetEmail(email: correo.trim());
      return true;
    } catch (e) {
      errorMensaje.value = 'No se pudo enviar el correo de recuperación.'; return false;
    } finally { cargando.value = false; }
  }

  Future<void> cerrarSesion() async {
    try {
      await Get.put(NotificacionesController()).eliminarToken();
      await _auth.signOut();
      if (_googleSignInListo) await GoogleSignIn.instance.signOut();
      // Limpia caché para que la próxima cuenta no la herede.
      await _db.terminate();
      await _db.clearPersistence();
      await _storage.erase();
      Get.offAllNamed('/login');
    } catch (e) {
      errorMensaje.value = 'No se pudo cerrar sesión.';
    }
  }

  Future<bool> actualizarPerfil(String nombre, String telefono) async {
    errorMensaje.value = '';
    final String? uid = _auth.currentUser?.uid;
    if (uid == null || nombre.trim().isEmpty || telefono.trim().isEmpty) {
      errorMensaje.value = MensajesError.camposInvalidos; return false;
    }
    return _actualizarCampos(uid, {'nombre': nombre.trim(), 'telefono': telefono.trim()},
        alGuardar: () => _storage.write('nombre', nombre.trim()));
  }

  Future<bool> cambiarRolUsuario(String uid, String nuevoRol) =>
      _actualizarCampos(uid, {'rol': nuevoRol});

  Future<bool> cambiarActivoUsuario(String uid, bool activo) =>
      _actualizarCampos(uid, {'activo': activo});

  Future<bool> _actualizarCampos(String uid, Map<String, dynamic> datos, {Future<void> Function()? alGuardar}) async {
    errorMensaje.value = '';
    cargando.value = true;
    try {
      await _db.collection('usuarios').doc(uid).update(datos);
      if (alGuardar != null) await alGuardar();
      return true;
    } catch (e) {
      errorMensaje.value = MensajesError.generico;
      return false;
    } finally {
      cargando.value = false;
    }
  }
}
