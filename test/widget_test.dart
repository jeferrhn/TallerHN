// Pruebas de lógica pura (Roles y los modelos fromJson/toJson).
// No son pruebas de widgets: LoginView y el resto de las pantallas
// usan AuthController, que llama a FirebaseAuth.instance/FirebaseFirestore.instance
// apenas se construyen — eso exige un FirebaseApp real (o un paquete
// de mocks como firebase_auth_mocks/fake_cloud_firestore, que no están
// en la lista de 7 paquetes permitidos). Probar esas pantallas de
// verdad requiere una app de Firebase real (prueba de integración),
// no una prueba de widgets aislada.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:proyecto_movil2/Models/cita_model.dart';
import 'package:proyecto_movil2/Models/servicio_model.dart';
import 'package:proyecto_movil2/Models/usuario_model.dart';
import 'package:proyecto_movil2/Models/vehiculo_model.dart';
import 'package:proyecto_movil2/Utils/constantes.dart';

void main() {
  group('Roles.esStaff', () {
    test('taller y admin son staff; cliente no', () {
      expect(Roles.esStaff(Roles.taller), isTrue);
      expect(Roles.esStaff(Roles.admin), isTrue);
      expect(Roles.esStaff(Roles.cliente), isFalse);
      expect(Roles.esStaff(''), isFalse);
    });
  });

  group('UsuarioModel', () {
    test('toJson/fromJson conservan los datos', () {
      final original = UsuarioModel(
        uid: 'u1',
        nombre: 'Ana',
        correo: 'ana@correo.com',
        rol: Roles.cliente,
        telefono: '9999-9999',
        dni: '0801199912345',
        fechaRegistro: DateTime(2026, 1, 1),
        activo: true,
      );
      final reconstruido = UsuarioModel.fromJson(original.toJson());
      expect(reconstruido.uid, original.uid);
      expect(reconstruido.nombre, original.nombre);
      expect(reconstruido.rol, original.rol);
      expect(reconstruido.activo, isTrue);
    });

    test('fromJson con Map vacío no truena y usa valores por defecto', () {
      final usuario = UsuarioModel.fromJson({});
      expect(usuario.uid, '');
      expect(usuario.activo, isTrue);
    });
  });

  group('VehiculoModel', () {
    test('toJson/fromJson conservan el historial de estados', () {
      final original = VehiculoModel(
        id: 'v1',
        clienteId: 'u1',
        placa: 'HAB1234',
        marca: 'Toyota',
        modelo: 'Corolla',
        anno: 2020,
        color: 'Gris',
        estado: EstadosVehiculo.enProceso,
        fechaIngreso: DateTime(2026, 1, 1),
        historialEstados: [
          HistorialEstadoVehiculo(estado: EstadosVehiculo.enEspera, fecha: DateTime(2026, 1, 1)),
          HistorialEstadoVehiculo(estado: EstadosVehiculo.enProceso, fecha: DateTime(2026, 1, 2)),
        ],
      );
      final reconstruido = VehiculoModel.fromJson(original.toJson());
      expect(reconstruido.placa, 'HAB1234');
      expect(reconstruido.estado, EstadosVehiculo.enProceso);
      expect(reconstruido.historialEstados.length, 2);
      expect(reconstruido.historialEstados.last.estado, EstadosVehiculo.enProceso);
    });
  });

  group('CitaModel', () {
    test('toJson/fromJson conservan fecha y estado', () {
      final original = CitaModel(
        id: 'c1',
        clienteId: 'u1',
        clienteNombre: '',
        clienteTelefono: '',
        vehiculo: 'Corolla',
        placa: 'HAB1234',
        fecha: DateTime(2026, 3, 10),
        hora: '14:30',
        servicioId: 's1',
        servicioNombre: 'Cambio de aceite',
        fechaCreacion: DateTime(2026, 1, 1),
      );
      final reconstruido = CitaModel.fromJson(original.toJson());
      expect(reconstruido.hora, '14:30');
      expect(reconstruido.estado, 'pendiente');
      expect((reconstruido.fecha).year, 2026);
    });
  });

  group('ServicioModel', () {
    test('toJson/fromJson conservan precio y duración', () {
      final original = ServicioModel(
        id: 'sv1',
        nombre: 'Cambio de aceite',
        descripcion: 'Aceite y filtro',
        precio: 350.5,
        duracionEstimada: 45,
        fechaCreacion: DateTime(2026, 1, 1),
      );
      final reconstruido = ServicioModel.fromJson(original.toJson());
      expect(reconstruido.precio, 350.5);
      expect(reconstruido.duracionEstimada, 45);
      expect(reconstruido.activo, isTrue);
    });
  });

  test('Timestamp de Firestore no requiere un FirebaseApp inicializado', () {
    final ts = Timestamp.fromDate(DateTime(2026, 1, 1));
    expect(ts.toDate().year, 2026);
  });
}
