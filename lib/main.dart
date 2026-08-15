import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'Controllers/notificaciones_controller.dart';
import 'firebase_options.dart';
import 'Utils/enrutador_rol.dart';
import 'Views/auth/login_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Future.wait([
    _inicializarFirebase(),
    _enTryCatch('GetStorage', GetStorage.init()),
    _enTryCatch('intl', initializeDateFormatting('es')),
  ]);

  final GetStorage almacenamiento = GetStorage();
  final bool sesionActiva = almacenamiento.read('sesionActiva') ?? false;
  final String rol = almacenamiento.read('rol') ?? '';

  // Guarda el token cada vez que haya usuario, sin límite de tiempo.
  if (sesionActiva) {
    FirebaseAuth.instance.authStateChanges().listen((usuario) {
      if (usuario != null) Get.put(NotificacionesController()).obtenerToken();
    });
  }

  runApp(TallerHNApp(sesionActiva: sesionActiva, rol: rol));
}

Future<void> _inicializarFirebase() async {
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    // ignore: avoid_print
    print('Error al inicializar Firebase: $e');
  }
}

Future<void> _enTryCatch(String nombre, Future<void> tarea) async {
  try {
    await tarea;
  } catch (e) {
    // ignore: avoid_print
    print('Error al inicializar $nombre: $e');
  }
}

class TallerHNApp extends StatelessWidget {
  final bool sesionActiva;
  final String rol;

  const TallerHNApp({super.key, required this.sesionActiva, required this.rol});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'TallerHN',
      debugShowCheckedModeBanner: false,
      theme:
          ThemeData(primaryColor: const Color(0xFF0D47A1), useMaterial3: true),
      home: sesionActiva ? pantallaSegunRol(rol) : const LoginView(),
      getPages: [GetPage(name: '/login', page: () => const LoginView())],
    );
  }
}
