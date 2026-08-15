import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'constantes.dart';
import '../Views/cliente/home_cliente.dart';
import '../Views/taller/usa_plataforma_web_view.dart';
import '../Views/web/panel_web_shell.dart';
import '../Views/web/usa_app_movil_view.dart';

Widget pantallaSegunRol(String rol) {
  final bool esStaff = Roles.esStaff(rol);

  if (kIsWeb) {
    return esStaff ? const PanelWebShell() : const UsaAppMovilView();
  }
  return esStaff ? const UsaPlataformaWebView() : const HomeCliente();
}
