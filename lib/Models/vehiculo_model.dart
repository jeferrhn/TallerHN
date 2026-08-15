import 'package:cloud_firestore/cloud_firestore.dart';

class HistorialEstadoVehiculo {
  final String estado; // en_espera, en_proceso o listo — ver EstadosVehiculo
  final DateTime fecha;

  HistorialEstadoVehiculo({
    required this.estado,
    required this.fecha,
  });

  factory HistorialEstadoVehiculo.fromJson(Map<String, dynamic> json) {
    return HistorialEstadoVehiculo(
      estado: json['estado'] as String? ?? '',
      fecha: json['fecha'] is Timestamp
          ? (json['fecha'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'estado': estado,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}

class VehiculoModel {
  final String id;
  final String clienteId;
  final String placa;
  final String marca;
  final String modelo;
  final int anno;
  final String color;
  final String estado; // en_espera, en_proceso o listo — ver EstadosVehiculo
  final DateTime fechaIngreso;
  final List<HistorialEstadoVehiculo> historialEstados;

  VehiculoModel({
    required this.id,
    required this.clienteId,
    required this.placa,
    required this.marca,
    required this.modelo,
    required this.anno,
    required this.color,
    this.estado = 'en_espera',
    required this.fechaIngreso,
    this.historialEstados = const [],
  });

  factory VehiculoModel.fromJson(Map<String, dynamic> json) {
    return VehiculoModel(
      id: json['id'] as String? ?? '',
      clienteId: json['clienteId'] as String? ?? '',
      placa: json['placa'] as String? ?? '',
      marca: json['marca'] as String? ?? '',
      modelo: json['modelo'] as String? ?? '',
      anno: (json['anno'] as num?)?.toInt() ?? 0,
      color: json['color'] as String? ?? '',
      estado: json['estado'] as String? ?? 'en_espera',
      fechaIngreso: json['fechaIngreso'] is Timestamp
          ? (json['fechaIngreso'] as Timestamp).toDate()
          : DateTime.now(),
      historialEstados: (json['historialEstados'] as List<dynamic>?)
              ?.map((e) => HistorialEstadoVehiculo.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'clienteId': clienteId,
      'placa': placa,
      'marca': marca,
      'modelo': modelo,
      'anno': anno,
      'color': color,
      'estado': estado,
      'fechaIngreso': Timestamp.fromDate(fechaIngreso),
      'historialEstados': historialEstados.map((h) => h.toJson()).toList(),
    };
  }

  VehiculoModel copyWith({
    String? id,
    String? clienteId,
    String? placa,
    String? marca,
    String? modelo,
    int? anno,
    String? color,
    String? estado,
    DateTime? fechaIngreso,
    List<HistorialEstadoVehiculo>? historialEstados,
  }) {
    return VehiculoModel(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      placa: placa ?? this.placa,
      marca: marca ?? this.marca,
      modelo: modelo ?? this.modelo,
      anno: anno ?? this.anno,
      color: color ?? this.color,
      estado: estado ?? this.estado,
      fechaIngreso: fechaIngreso ?? this.fechaIngreso,
      historialEstados: historialEstados ?? this.historialEstados,
    );
  }
}
