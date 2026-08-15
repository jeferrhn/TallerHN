import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';

import '../../Models/cita_model.dart';
import '../../Utils/constantes.dart';
import '../../Utils/helper.dart';
import 'catalogo_view.dart';
import 'mis_citas_view.dart';

const String _kColeccionCitas = 'citas';

/// Junta fecha y hora; si falla, usa el día.
DateTime _fechaHoraCita(CitaModel cita) {
  try {
    final DateTime horaParseada = DateFormat('HH:mm').parse(cita.hora);
    return DateTime(
      cita.fecha.year,
      cita.fecha.month,
      cita.fecha.day,
      horaParseada.hour,
      horaParseada.minute,
    );
  } catch (_) {
    return cita.fecha;
  }
}

class InicioClienteView extends StatelessWidget {
  const InicioClienteView({super.key});

  @override
  Widget build(BuildContext context) {
    final String nombre = GetStorage().read('nombre') ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(nombre.isNotEmpty ? 'Hola, $nombre' : 'Inicio'),
        centerTitle: true,
        backgroundColor: ColoresApp.azulOscuro,
        foregroundColor: ColoresApp.blanco,
      ),
      body: UidBuilder(
        builder: (context, uid) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CardProximaCita(uid: uid),
              const SizedBox(height: 16),
              const _AccesoCatalogo(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardProximaCita extends StatelessWidget {
  final String uid;

  const _CardProximaCita({required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      // Con 20 alcanza; solo necesitamos la próxima cita.
      stream: FirebaseFirestore.instance
          .collection(_kColeccionCitas)
          .where('clienteId', isEqualTo: uid)
          .limit(20)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _TarjetaCargando();
        }
        if (snapshot.hasError) {
          return const SizedBox.shrink();
        }

        final List<CitaModel> proximas = (snapshot.data?.docs ?? [])
            .map((doc) => CitaModel.fromJson(doc.data()))
            .where((c) => c.estado == 'pendiente' || c.estado == 'confirmada')
            .where((c) => _fechaHoraCita(c).isAfter(DateTime.now()))
            .toList()
          ..sort((a, b) => _fechaHoraCita(a).compareTo(_fechaHoraCita(b)));

        if (proximas.isEmpty) return const SizedBox.shrink();
        final CitaModel cita = proximas.first;

        return Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Get.to(() => const MisCitasView()),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.event_available,
                          color: ColoresApp.azulOscuro, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        'Próxima cita',
                        style: TextStyle(
                            fontSize: 13, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    cita.servicioNombre,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.schedule,
                          size: 15, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(
                        '${formatearFecha(cita.fecha)} · ${cita.hora}',
                        style: TextStyle(
                            color: Colors.grey.shade700, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AccesoCatalogo extends StatelessWidget {
  const _AccesoCatalogo();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      color: ColoresApp.azulOscuro,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Get.to(() => const CatalogoView()),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.build, color: ColoresApp.blanco, size: 26),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Catálogo de servicios',
                      style: TextStyle(
                        color: ColoresApp.blanco,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Ver todos los servicios disponibles',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: ColoresApp.blanco),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaCargando extends StatelessWidget {
  const _TarjetaCargando();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
              strokeWidth: 2.5, color: ColoresApp.azulOscuro),
        ),
      ),
    );
  }
}
