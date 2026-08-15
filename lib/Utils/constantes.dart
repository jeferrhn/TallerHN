import 'package:flutter/material.dart';

class Roles {
  Roles._();

  static const String cliente = 'cliente';
  static const String taller = 'taller';
  static const String admin = 'admin';

  static bool esStaff(String rol) => rol == taller || rol == admin;
}

class EstadosVehiculo {
  EstadosVehiculo._();

  static const String enEspera = 'en_espera';
  static const String enProceso = 'en_proceso';
  static const String listo = 'listo';
}

class ColoresApp {
  ColoresApp._();

  static const Color azulOscuro = Color(0xFF0D47A1);
  static const Color blanco = Colors.white;
}

class MensajesError {
  MensajesError._();

  static const String generico = 'Ocurrió un error. Intenta de nuevo.';
  static const String sinConexion =
      'No hay conexión a internet. Verifica tu red e intenta de nuevo.';
  static const String sesionExpirada = 'Tu sesión expiró. Inicia sesión de nuevo.';
  static const String camposInvalidos = 'Revisa los campos marcados en rojo.';
  static const String permisoDenegado = 'No tienes permiso para realizar esta acción.';
  static const String servidorNoDisponible =
      'No se pudo conectar con el servidor. Intenta más tarde.';
}

// Horario de ejemplo; ajusta al horario real del taller.
class HorarioTaller {
  HorarioTaller._();

  static const TimeOfDay horaInicio = TimeOfDay(hour: 8, minute: 0);
  static const TimeOfDay horaFin = TimeOfDay(hour: 17, minute: 0);
}
