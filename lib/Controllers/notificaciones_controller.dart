import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';

class NotificacionesController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _coleccion = 'usuarios';
  @override
  void onInit() {
    super.onInit();
    FirebaseMessaging.onMessage.listen(manejarNotificacionPrimerPlano);
    FirebaseMessaging.onMessageOpenedApp
        .listen(manejarNotificacionSegundoPlano);
    // FCM a veces rota el token solo.
    FirebaseMessaging.instance.onTokenRefresh.listen(_guardarToken);
  }

  Future<void> obtenerToken() async {
    try {
      final NotificationSettings permiso =
          await FirebaseMessaging.instance.requestPermission();
      if (permiso.authorizationStatus == AuthorizationStatus.denied) return;
      final String? token = await FirebaseMessaging.instance.getToken();
      if (token != null) await _guardarToken(token);
    } catch (e) {
      // ignore: avoid_print
      print('No se pudo obtener/guardar el token FCM: $e');
    }
  }

  Future<void> _guardarToken(String token) async {
    final String? uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      await _db.collection(_coleccion).doc(uid).update({'tokenFCM': token});
    } catch (e) {
      // ignore: avoid_print
      print('No se pudo guardar el token FCM: $e');
    }
  }

  Future<void> eliminarToken() async {
    final String? uid = _auth.currentUser?.uid;
    if (uid == null) return;
    try {
      await _db.collection(_coleccion).doc(uid).update({'tokenFCM': null});
      await FirebaseMessaging.instance.deleteToken();
    } catch (e) {
      // ignore: avoid_print
      print('No se pudo eliminar el token FCM: $e');
    }
  }

  // Con la app abierta, FCM no muestra nada solo.
  void manejarNotificacionPrimerPlano(RemoteMessage mensaje) {
    // ignore: avoid_print
    print('Notificación en primer plano: ${mensaje.notification?.title}');
  }

  // Cubre la app minimizada; si está cerrada, falta otro handler.
  void manejarNotificacionSegundoPlano(RemoteMessage mensaje) {
    // ignore: avoid_print
    print('Notificación abierta desde segundo plano: ${mensaje.data}');
  }
}
