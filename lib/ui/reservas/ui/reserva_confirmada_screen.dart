import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/reserva.dart';
import '../../core/app_contenedor.dart';
import '../../core/sesion_viewmodel.dart';
import '../../core/ui/button.dart';
import '../../core/ui/tema_app.dart';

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
  const ReservaRevisionScreen({
    super.key,
    required this.datosRevision,
  });

  final RevisionReservaExtra datosRevision;

  @override
  State<ReservaRevisionScreen> createState() => _ReservaRevisionScreenState();
}

class _ReservaRevisionScreenState extends State<ReservaRevisionScreen> {
  bool _guardando = false;

  String _formatFecha(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _confirmar() {
    if (_guardando) return;
    setState(() => _guardando = true);

    final borrador = widget.datosRevision.borrador;
    final usuarioActual = SesionViewModel.instancia.usuario;

    // Guardado de una sola reserva en el repositorio a nombre del usuario de sesión
    final reservaGuardada =
        AppContenedor.instancia.reservasRepository.registrarReserva(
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

    // Navega directamente a /reservas/:id sustituyendo la ruta de revisión
    // para que "Atrás" no vuelva a la pantalla de revisión ni repita el envío.
    context.go(
      '/reservas/${reservaGuardada.id}',
      extra: {'recienConfirmada': true},
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;
    final r = widget.datosRevision.borrador;
    final espacio = r.espacio;
    final duracion = widget.datosRevision.duracionHoras;
    final precioBase = widget.datosRevision.precioBaseCentimos;
    final precioExtras = widget.datosRevision.precioExtras;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            // Regresa a la pantalla anterior del formulario conservando los valores
            context.pop();
          },
        ),
        title: const Text('Revisión de la reserva'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.35),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColores.colorSecundario,
                  width: 1.5,
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.assignment_outlined,
                    color: AppColores.colorSecundario,
                    size: 48,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Revisa los datos antes de confirmar',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: esOscuro
                          ? Colors.white
                          : AppColores.colorPrincipalOscuro,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Puedes volver atrás a editar sin perder ningún dato antes de confirmar.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: esOscuro ? Colors.white70 : AppColores.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tarjeta de datos de la reserva
            Text(
              'Detalles de la reserva',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Fila(etiqueta: 'Espacio:', valor: espacio.nombre, destacado: true),
                    _Fila(etiqueta: 'Ubicación:', valor: espacio.ubicacion),
                    _Fila(etiqueta: 'Actividad:', valor: r.actividad),
                    _Fila(
                      etiqueta: 'Asistentes:',
                      valor: '${r.asistentes} personas (aforo máx. ${espacio.aforo})',
                    ),
                    const Divider(height: 20),
                    _Fila(etiqueta: 'Fecha:', valor: _formatFecha(r.inicio)),
                    _Fila(
                      etiqueta: 'Horario:',
                      valor:
                          '${r.inicio.hour.toString().padLeft(2, '0')}:00 a ${r.fin.hour.toString().padLeft(2, '0')}:00',
                    ),
                    _Fila(
                      etiqueta: 'Duración:',
                      valor: '$duracion hora${duracion == 1 ? '' : 's'} exacta${duracion == 1 ? '' : 's'}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tarjeta de contacto del local
            Text(
              'Contacto y condiciones del local',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Fila(
                      etiqueta: 'Ubicación:',
                      valor: espacio.ubicacion,
                    ),
                    _Fila(
                      etiqueta: 'Horario general:',
                      valor: espacio.horario,
                    ),
                    _Fila(
                      etiqueta: 'Condiciones:',
                      valor: espacio.condicionesUso,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: const [
                        Icon(Icons.contact_mail_outlined, size: 16, color: AppColores.colorSecundario),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Soporte y dudas: administracion@espacios.local',
                            style: TextStyle(fontSize: 13, color: AppColores.textoSecundario),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Desglose económico
            Text(
              'Desglose económico',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _FilaPrecio(
                      concepto:
                          'Tarifa por hora (${(espacio.precioHoraCentimos / 100).toStringAsFixed(2)} EUR × $duracion h):',
                      importe: '${(precioBase / 100).toStringAsFixed(2)} EUR',
                    ),
                    if (r.servicios.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ...r.servicios.map((s) => _FilaPrecio(
                            concepto: 'Extra: $s (pago único)',
                            importe: 'Incluido en extras',
                            secundario: true,
                          )),
                      const SizedBox(height: 6),
                      _FilaPrecio(
                        concepto: 'Total extras seleccionados:',
                        importe: '${(precioExtras / 100).toStringAsFixed(2)} EUR',
                      ),
                    ],
                    const Divider(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total a abonar:',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${(r.precioTotalCentimos / 100).toStringAsFixed(2)} EUR',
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
            const SizedBox(height: 24),

            // Botón Confirmar
            Boton(
              texto: _guardando ? 'Confirmando reserva...' : 'Confirmar reserva',
              icono: Icons.check_circle_outline,
              ancho: double.infinity,
              onPressed: _guardando ? () {} : _confirmar,
            ),
            const SizedBox(height: 10),

            // Botón Volver a editar
            Boton(
              texto: 'Volver a editar',
              tipo: TipoBoton.secundario,
              icono: Icons.edit_outlined,
              ancho: double.infinity,
              onPressed: () => context.pop(),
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
    this.destacado = false,
  });

  final String etiqueta;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              etiqueta,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColores.textoSecundario,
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

class _FilaPrecio extends StatelessWidget {
  const _FilaPrecio({
    required this.concepto,
    required this.importe,
    this.secundario = false,
  });

  final String concepto;
  final String importe;
  final bool secundario;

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
                fontSize: secundario ? 12 : 14,
                color: secundario ? AppColores.textoSecundario : null,
              ),
            ),
          ),
          Text(
            importe,
            style: TextStyle(
              fontSize: secundario ? 12 : 14,
              fontWeight: secundario ? FontWeight.normal : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
