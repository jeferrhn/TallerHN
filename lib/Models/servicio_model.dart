import 'package:cloud_firestore/cloud_firestore.dart';

class ServicioModel {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int duracionEstimada; // en minutos
  final bool activo;
  final DateTime fechaCreacion;

  ServicioModel({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.duracionEstimada,
    this.activo = true,
    required this.fechaCreacion,
  });

  factory ServicioModel.fromJson(Map<String, dynamic> json) {
    return ServicioModel(
      id: json['id'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      descripcion: json['descripcion'] as String? ?? '',
      precio: (json['precio'] as num?)?.toDouble() ?? 0,
      duracionEstimada: (json['duracionEstimada'] as num?)?.toInt() ?? 0,
      activo: json['activo'] as bool? ?? true,
      fechaCreacion: json['fechaCreacion'] is Timestamp
          ? (json['fechaCreacion'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'duracionEstimada': duracionEstimada,
      'activo': activo,
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
    };
  }

  ServicioModel copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    double? precio,
    int? duracionEstimada,
    bool? activo,
    DateTime? fechaCreacion,
  }) {
    return ServicioModel(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      duracionEstimada: duracionEstimada ?? this.duracionEstimada,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}
