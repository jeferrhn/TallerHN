import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

import '../../Utils/constantes.dart';

class ReportesView extends StatelessWidget {
  const ReportesView({super.key});

  @override
  Widget build(BuildContext context) {
    final String rol = GetStorage().read('rol') ?? '';
    final bool esAdmin = rol == Roles.admin;
    final FirebaseFirestore db = FirebaseFirestore.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _TarjetaMetrica(
              titulo: 'Citas pendientes',
              icono: Icons.event_available,
              color: Colors.orange,
              conteo: _contarEnVivo(db.collection('citas').where('estado', isEqualTo: 'pendiente')),
            ),
            _TarjetaMetrica(
              titulo: 'Vehículos registrados',
              icono: Icons.directions_car_outlined,
              color: Colors.amber.shade700,
              conteo: _contarEnVivo(
                  db.collection('vehiculos').where('estado', isEqualTo: EstadosVehiculo.enEspera)),
            ),
            _TarjetaMetrica(
              titulo: 'Vehículos en proceso',
              icono: Icons.build,
              color: Colors.blue,
              conteo: _contarEnVivo(
                  db.collection('vehiculos').where('estado', isEqualTo: EstadosVehiculo.enProceso)),
            ),
            _TarjetaMetrica(
              titulo: 'Vehículos listos',
              icono: Icons.check_circle,
              color: Colors.green,
              conteo:
                  _contarEnVivo(db.collection('vehiculos').where('estado', isEqualTo: EstadosVehiculo.listo)),
            ),
            _TarjetaMetrica(
              titulo: 'Servicios activos',
              icono: Icons.miscellaneous_services,
              color: ColoresApp.azulOscuro,
              conteo: _contarEnVivo(db.collection('servicios').where('activo', isEqualTo: true)),
            ),
            if (esAdmin) ...[
              _TarjetaMetrica(
                titulo: 'Clientes registrados',
                icono: Icons.people_outline,
                color: Colors.teal,
                conteo: _contarEnVivo(db.collection('usuarios').where('rol', isEqualTo: Roles.cliente)),
              ),
              _TarjetaMetrica(
                titulo: 'Cuentas de taller',
                icono: Icons.engineering,
                color: Colors.indigo,
                conteo: _contarEnVivo(db.collection('usuarios').where('rol', isEqualTo: Roles.taller)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Cuenta en vivo: se actualiza con cada cambio.
Stream<int> _contarEnVivo(Query<Map<String, dynamic>> consulta) {
  return consulta.snapshots().map((snapshot) => snapshot.docs.length);
}

class _TarjetaMetrica extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final Color color;
  final Stream<int> conteo;

  const _TarjetaMetrica({
    required this.titulo,
    required this.icono,
    required this.color,
    required this.conteo,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icono, color: color),
              ),
              const SizedBox(height: 16),
              StreamBuilder<int>(
                stream: conteo,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const SizedBox(
                        width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2));
                  }
                  if (snapshot.hasError) {
                    return const Text('—', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold));
                  }
                  return Text(
                    '${snapshot.data ?? 0}',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  );
                },
              ),
              const SizedBox(height: 4),
              Text(titulo, style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
