import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/reserva.dart';
import '../../core/app_contenedor.dart';
import '../../core/sesion_viewmodel.dart';
import 'components/revision/revision_acciones.dart';
import 'components/revision/revision_banner.dart';
import 'components/revision/revision_contacto_card.dart';
import 'components/revision/revision_datos_card.dart';
import 'components/revision/revision_desglose_card.dart';

/// Datos que viajan a la pantalla de revisión
class RevisionReservaExtra {
  const RevisionReservaExtra({
    required this.borrador,
    required this.duracionHoras,
    required this.precioBaseCentimos,
    required this.precioExtras,
  });

  final Reserva borrador;
  final int duracionHoras;
  final int precioBaseCentimos;
  final int precioExtras;
}

class ReservaRevisionScreen extends StatefulWidget {
  const ReservaRevisionScreen({super.key, required this.datosRevision});

  final RevisionReservaExtra datosRevision;

  @override
  State<ReservaRevisionScreen> createState() => _ReservaRevisionScreenState();
}

class _ReservaRevisionScreenState extends State<ReservaRevisionScreen> {
  bool _guardando = false;

  void _confirmar() {
    if (_guardando) return;
    setState(() => _guardando = true);

    final borrador = widget.datosRevision.borrador;
    final usuarioActual = SesionViewModel.instancia.usuario;
    final reservaGuardada = AppContenedor.instancia.reservasRepository
        .registrarReserva(
          espacioId: borrador.espacio.id,
          usuarioId: usuarioActual?.id ?? borrador.usuario.id,
          actividad: borrador.actividad,
          inicio: borrador.inicio,
          fin: borrador.fin,
          asistentes: borrador.asistentes,
          servicios: borrador.servicios,
          precioTotalCentimos: borrador.precioTotalCentimos,
          moneda: borrador.moneda,
        );

    // Sustituye la ruta de revisión para no repetir el envío al volver atrás.
    context.go(
      '/reservas/${reservaGuardada.id}',
      extra: {'recienConfirmada': true},
    );
  }

  @override
  Widget build(BuildContext context) {
    final reserva = widget.datosRevision.borrador;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: context.pop),
        title: const Text('Revisión de la reserva'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const RevisionBanner(),
            const SizedBox(height: 20),
            RevisionDatosCard(
              reserva: reserva,
              duracionHoras: widget.datosRevision.duracionHoras,
            ),
            const SizedBox(height: 16),
            RevisionContactoCard(espacio: reserva.espacio),
            const SizedBox(height: 16),
            RevisionDesgloseCard(
              reserva: reserva,
              duracionHoras: widget.datosRevision.duracionHoras,
              precioBaseCentimos: widget.datosRevision.precioBaseCentimos,
              precioExtrasCentimos: widget.datosRevision.precioExtras,
            ),
            const SizedBox(height: 24),
            RevisionAcciones(
              guardando: _guardando,
              onConfirmar: _confirmar,
              onVolver: context.pop,
            ),
          ],
        ),
      ),
    );
  }
}
