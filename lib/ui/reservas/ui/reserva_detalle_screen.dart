import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/reserva.dart';
import '../../core/ui/button.dart';
import '../../core/ui/tema_app.dart';

/// Pantalla de detalle para /reservas/:id
class ReservaDetalleScreen extends StatelessWidget {
  const ReservaDetalleScreen({
    super.key,
    required this.reserva,
    this.recienConfirmada = false,
  });

  final Reserva reserva;
  final bool recienConfirmada;

  String _formatFecha(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    final (estadoTexto, estadoColor) = switch (reserva.estado) {
      EstadoReserva.confirmada => ('Confirmada', AppColores.exito),
      EstadoReserva.pendiente => ('Pendiente', AppColores.colorSecundario),
      EstadoReserva.cancelada => ('Cancelada', AppColores.error),
    };

    final esMismoDia = reserva.inicio.year == reserva.fin.year &&
        reserva.inicio.month == reserva.fin.month &&
        reserva.inicio.day == reserva.fin.day;

    final fechaTexto = esMismoDia
        ? _formatFecha(reserva.inicio)
        : '${_formatFecha(reserva.inicio)} al ${_formatFecha(reserva.fin)}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        // Al pulsar atrás desde la reserva confirmada, vuelve a Mis reservas
        // evitando volver a la revisión o repetir el envío.
        context.go('/reservas');
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => context.go('/reservas')),
          title: Text(recienConfirmada ? 'Reserva confirmada' : reserva.espacio.nombre),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: estadoColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: estadoColor),
              ),
              child: Text(
                estadoTexto,
                style: TextStyle(
                  color: estadoColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (recienConfirmada) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(115, 155, 139, 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColores.exito, width: 1.5),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppColores.exito, size: 36),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Reserva confirmada',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Tu solicitud ha quedado guardada con éxito en tu cuenta.',
                            style: TextStyle(fontSize: 13, color: AppColores.textoSecundario),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Información de la reserva',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Divider(height: 20),
                    _Fila(
                        etiqueta: 'Espacio',
                        valor: reserva.espacio.nombre,
                        esOscuro: esOscuro),
                    _Fila(
                        etiqueta: 'Ubicación',
                        valor: reserva.espacio.ubicacion,
                        esOscuro: esOscuro),
                    _Fila(
                        etiqueta: 'Actividad',
                        valor: reserva.actividad,
                        esOscuro: esOscuro),
                    _Fila(
                        etiqueta: 'Asistentes',
                        valor: '${reserva.asistentes} personas',
                        esOscuro: esOscuro),
                    _Fila(
                        etiqueta: esMismoDia ? 'Fecha' : 'Fechas',
                        valor: fechaTexto,
                        esOscuro: esOscuro),
                    _Fila(
                      etiqueta: 'Horario',
                      valor:
                          '${reserva.inicio.hour.toString().padLeft(2, '0')}:00 – ${reserva.fin.hour.toString().padLeft(2, '0')}:00',
                      esOscuro: esOscuro,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (reserva.servicios.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Servicios y extras contratados',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...reserva.servicios.map(
                        (s) => ListTile(
                          dense: true,
                          leading:
                              const Icon(Icons.check_circle_outline, size: 20),
                          title: Text(s),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total abonado/previsto:',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${(reserva.precioTotalCentimos / 100).toStringAsFixed(2)} ${reserva.moneda}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: esOscuro
                            ? AppColores.colorSecundario
                            : AppColores.colorPrincipal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Botón Ver mis reservas
            Boton(
              texto: 'Ver mis reservas',
              icono: Icons.calendar_today_outlined,
              ancho: double.infinity,
              onPressed: () => context.go('/reservas'),
            ),
            const SizedBox(height: 10),

            // Botón Volver a inicio / catálogo
            Boton(
              texto: 'Volver al catálogo',
              tipo: TipoBoton.secundario,
              icono: Icons.home_outlined,
              ancho: double.infinity,
              onPressed: () => context.go('/espacios'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({
    required this.etiqueta,
    required this.valor,
    required this.esOscuro,
  });

  final String etiqueta;
  final String valor;
  final bool esOscuro;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              etiqueta,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
              ),
            ),
          ),
          Expanded(child: Text(valor)),
        ],
      ),
    );
  }
}
