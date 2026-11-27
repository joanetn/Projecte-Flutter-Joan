import 'package:flutter/material.dart';

import '../../../domain/models/reserva.dart';
import '../../core/ui/button.dart';
import '../../core/ui/tema_app.dart';

class ReservaConfirmadaScreen extends StatelessWidget {
  const ReservaConfirmadaScreen({
    super.key,
    required this.reserva,
    required this.duracionHoras,
    required this.precioBaseCentimos,
    required this.precioServiciosCentimos,
    this.numeroDias = 1,
    required this.onVolverInicio,
  });

  final Reserva reserva;
  final int duracionHoras;
  final int precioBaseCentimos;
  final int precioServiciosCentimos;
  final int numeroDias;
  final VoidCallback onVolverInicio;

  String _formatFecha(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    final fechaTexto = numeroDias > 1
        ? '${_formatFecha(reserva.inicio)} al ${_formatFecha(reserva.fin)} ($numeroDias días)'
        : _formatFecha(reserva.inicio);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmación de reserva'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color.fromRGBO(115, 155, 139, 0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColores.exito, width: 1.5),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.check_circle,
                    color: AppColores.exito,
                    size: 56,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '¡Solicitud Registrada!',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: esOscuro ? Colors.white : AppColores.colorPrincipalOscuro,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Esta es una reserva simulada. No se ha realizado ningún cobro real ni bloqueo en sistemas externos.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Resumen de la reserva',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FilaResumen(
                      etiqueta: 'Espacio:',
                      valor: reserva.espacio.nombre,
                      destacado: true,
                    ),
                    _FilaResumen(
                      etiqueta: 'Ubicación:',
                      valor: reserva.espacio.ubicacion,
                    ),
                    _FilaResumen(
                      etiqueta: 'Actividad:',
                      valor: reserva.actividad,
                    ),
                    _FilaResumen(
                      etiqueta: 'Asistentes:',
                      valor: '${reserva.asistentes} personas (aforo máx. ${reserva.espacio.aforo})',
                    ),
                    const Divider(height: 24),
                    _FilaResumen(
                      etiqueta: numeroDias > 1 ? 'Fechas:' : 'Fecha:',
                      valor: fechaTexto,
                    ),
                    _FilaResumen(
                      etiqueta: 'Horario:',
                      valor: '${reserva.inicio.hour.toString().padLeft(2, '0')}:00 a ${reserva.fin.hour.toString().padLeft(2, '0')}:00${numeroDias > 1 ? ' (cada día)' : ''}',
                    ),
                    _FilaResumen(
                      etiqueta: 'Duración diaria:',
                      valor: '$duracionHoras hora${duracionHoras == 1 ? '' : 's'} por jornada',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Desglose económico',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _FilaEconomica(
                      concepto: numeroDias > 1
                          ? 'Alquiler del espacio ($duracionHoras h/día × $numeroDias días)'
                          : 'Alquiler del espacio ($duracionHoras h)',
                      importe: '${(precioBaseCentimos / 100).toStringAsFixed(2)} EUR',
                    ),
                    if (reserva.servicios.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...reserva.servicios.map((s) => _FilaEconomica(
                            concepto: numeroDias > 1
                                ? 'Servicio extra: $s ($numeroDias días)'
                                : 'Servicio extra: $s',
                            importe: 'Incluido en extras',
                            esSecundario: true,
                          )),
                      const SizedBox(height: 6),
                      _FilaEconomica(
                        concepto: 'Subtotal servicios adicionales',
                        importe: '${(precioServiciosCentimos / 100).toStringAsFixed(2)} EUR',
                      ),
                    ],
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total simulado:',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${(reserva.precioTotalCentimos / 100).toStringAsFixed(2)} EUR',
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
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Boton(
              texto: 'Volver a Principal',
              icono: Icons.home_outlined,
              ancho: double.infinity,
              onPressed: onVolverInicio,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaResumen extends StatelessWidget {
  const _FilaResumen({
    required this.etiqueta,
    required this.valor,
    this.destacado = false,
  });

  final String etiqueta;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              etiqueta,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: theme.brightness == Brightness.dark
                    ? Colors.white70
                    : AppColores.textoSecundario,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: TextStyle(
                fontWeight: destacado ? FontWeight.bold : FontWeight.normal,
                fontSize: destacado ? 16 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaEconomica extends StatelessWidget {
  const _FilaEconomica({
    required this.concepto,
    required this.importe,
    this.esSecundario = false,
  });

  final String concepto;
  final String importe;
  final bool esSecundario;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              concepto,
              style: TextStyle(
                fontSize: esSecundario ? 12 : 14,
                color: esSecundario ? AppColores.textoSecundario : null,
              ),
            ),
          ),
          Text(
            importe,
            style: TextStyle(
              fontSize: esSecundario ? 12 : 14,
              fontWeight: esSecundario ? FontWeight.normal : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
