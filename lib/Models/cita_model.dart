import 'package:cloud_firestore/cloud_firestore.dart';

// Fecha y hora van separadas; hora es texto "HH:mm".
class CitaModel {
  final String id;
  final String clienteId;
  final String clienteNombre;
  final String clienteTelefono;
  final String vehiculo;
  final String placa;
  final DateTime fecha;
  final String hora;
  final String servicioId;
  final String servicioNombre;
  final String estado; // pendiente, confirmada, en_proceso, completada, cancelada
  final String notas;
  final DateTime fechaCreacion;

  CitaModel({
    required this.id,
    required this.clienteId,
    required this.clienteNombre,
    required this.clienteTelefono,
    required this.vehiculo,
    required this.placa,
    required this.fecha,
    required this.hora,
    required this.servicioId,
    required this.servicioNombre,
    this.estado = 'pendiente',
    this.notas = '',
    required this.fechaCreacion,
  });

  factory CitaModel.fromJson(Map<String, dynamic> json) {
    return CitaModel(
      id: json['id'] as String? ?? '',
      clienteId: json['clienteId'] as String? ?? '',
      clienteNombre: json['clienteNombre'] as String? ?? '',
      clienteTelefono: json['clienteTelefono'] as String? ?? '',
      vehiculo: json['vehiculo'] as String? ?? '',
      placa: json['placa'] as String? ?? '',
      fecha: json['fecha'] is Timestamp
          ? (json['fecha'] as Timestamp).toDate()
          : DateTime.now(),
      hora: json['hora'] as String? ?? '',
      servicioId: json['servicioId'] as String? ?? '',
      servicioNombre: json['servicioNombre'] as String? ?? '',
      estado: json['estado'] as String? ?? 'pendiente',
      notas: json['notas'] as String? ?? '',
      fechaCreacion: json['fechaCreacion'] is Timestamp
          ? (json['fechaCreacion'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clienteId': clienteId,
      'clienteNombre': clienteNombre,
      'clienteTelefono': clienteTelefono,
      'vehiculo': vehiculo,
      'placa': placa,
      'fecha': Timestamp.fromDate(fecha),
      'hora': hora,
      'servicioId': servicioId,
      'servicioNombre': servicioNombre,
      'estado': estado,
      'notas': notas,
      'fechaCreacion': Timestamp.fromDate(fechaCreacion),
    };
  }

  CitaModel copyWith({
    String? id,
    String? clienteId,
    String? clienteNombre,
    String? clienteTelefono,
    String? vehiculo,
    String? placa,
    DateTime? fecha,
    String? hora,
    String? servicioId,
    String? servicioNombre,
    String? estado,
    String? notas,
    DateTime? fechaCreacion,
  }) {
    return CitaModel(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      clienteNombre: clienteNombre ?? this.clienteNombre,
      clienteTelefono: clienteTelefono ?? this.clienteTelefono,
      vehiculo: vehiculo ?? this.vehiculo,
      placa: placa ?? this.placa,
      fecha: fecha ?? this.fecha,
      hora: hora ?? this.hora,
      servicioId: servicioId ?? this.servicioId,
      servicioNombre: servicioNombre ?? this.servicioNombre,
      estado: estado ?? this.estado,
      notas: notas ?? this.notas,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }
}
