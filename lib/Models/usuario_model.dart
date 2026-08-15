import 'package:cloud_firestore/cloud_firestore.dart';

class UsuarioModel {
  final String uid;
  final String nombre;
  final String correo;
  final String rol; // 'cliente' o 'taller' — ver lib/Utils/constantes.dart (Roles)
  final String telefono;
  final String dni; // número de identidad (Honduras: 13 dígitos)
  final String? tokenFCM; // puede no existir aún si no se ha generado/guardado
  final DateTime fechaRegistro;
  final bool activo;

  UsuarioModel({
    required this.uid,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.telefono,
    required this.dni,
    this.tokenFCM,
    required this.fechaRegistro,
    this.activo = true,
  });

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    return UsuarioModel(
      uid: json['uid'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      correo: json['correo'] as String? ?? '',
      rol: json['rol'] as String? ?? '',
      telefono: json['telefono'] as String? ?? '',
      dni: json['dni'] as String? ?? '',
      tokenFCM: json['tokenFCM'] as String?,
      fechaRegistro: json['fechaRegistro'] is Timestamp
          ? (json['fechaRegistro'] as Timestamp).toDate()
          : DateTime.now(),
      activo: json['activo'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'nombre': nombre,
      'correo': correo,
      'rol': rol,
      'telefono': telefono,
      'dni': dni,
      'tokenFCM': tokenFCM,
      'fechaRegistro': Timestamp.fromDate(fechaRegistro),
      'activo': activo,
    };
  }

  UsuarioModel copyWith({
    String? uid,
    String? nombre,
    String? correo,
    String? rol,
    String? telefono,
    String? dni,
    String? tokenFCM,
    DateTime? fechaRegistro,
    bool? activo,
  }) {
    return UsuarioModel(
      uid: uid ?? this.uid,
      nombre: nombre ?? this.nombre,
      correo: correo ?? this.correo,
      rol: rol ?? this.rol,
      telefono: telefono ?? this.telefono,
      dni: dni ?? this.dni,
      tokenFCM: tokenFCM ?? this.tokenFCM,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      activo: activo ?? this.activo,
    );
  }
}
