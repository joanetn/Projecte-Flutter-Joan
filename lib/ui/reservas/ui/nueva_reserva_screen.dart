import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/espacio.dart';
import '../../core/app_contenedor.dart';
import '../../core/ui/button.dart';
import '../../core/ui/dialogo_confirmacion.dart';
import '../../core/ui/tema_app.dart';
import '../../components/selector.dart';

import '../viewmodel/nueva_reserva_viewmodel.dart';
import 'reserva_confirmada_screen.dart';

class NuevaReservaScreen extends StatefulWidget {
  const NuevaReservaScreen({
    super.key,
    required this.espacio,
  });

  final Espacio espacio;

  @override
  State<NuevaReservaScreen> createState() => _NuevaReservaScreenState();
}

class _NuevaReservaScreenState extends State<NuevaReservaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _asistentesController = TextEditingController();
  late final NuevaReservaViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = NuevaReservaViewModel(
      espacio: widget.espacio,
      repository: AppContenedor.instancia.reservasRepository,
    );
    _asistentesController.text = _viewModel.asistentes.toString();
  }

  @override
  void dispose() {
    _asistentesController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _viewModel.fecha,
      locale: const Locale('es', 'ES'),
      selectableDayPredicate: (d) => _viewModel.esDiaHabil(d),
    );
    if (fecha != null && mounted) {
      _viewModel.setFecha(fecha);
    }
  }

  Future<void> _seleccionarHoraInicio() async {
    final horas = _viewModel.horasInicioDisponibles;
    final hora = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(
          'Hora de inicio\n(apertura: ${_viewModel.horaApertura}:00 – cierre: ${_viewModel.horaCierre}:00)',
          style: const TextStyle(fontSize: 15),
        ),
        children: horas
            .map(
              (h) => SimpleDialogOption(
                onPressed: () => Navigator.of(ctx).pop(h),
                child: Text(
                  '${h.toString().padLeft(2, '0')}:00',
                  style: TextStyle(
                    fontWeight: h == _viewModel.horaInicio
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
    if (hora != null) _viewModel.setHoraInicio(hora);
  }

  Future<void> _seleccionarHoraFin() async {
    final horas = _viewModel.horasFinDisponibles;
    final hora = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(
          'Hora de fin (mínimo 1 hora después de las ${_viewModel.horaInicio}:00)',
          style: const TextStyle(fontSize: 15),
        ),
        children: horas
            .map(
              (h) => SimpleDialogOption(
                onPressed: () => Navigator.of(ctx).pop(h),
                child: Text(
                  '${h.toString().padLeft(2, '0')}:00',
                  style: TextStyle(
                    fontWeight: h == _viewModel.horaFin
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            )
            .toList(),
      ),
    );
    if (hora != null) _viewModel.setHoraFin(hora);
  }

  String _formatFecha(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<bool> _confirmarDescarteSiHayCambios({required String consecuencia}) async {
    if (!_viewModel.hayCambios) return true;

    return await DialogoConfirmacion.mostrar(
      context: context,
      titulo: '¿Descartar cambios?',
      mensaje: 'Has realizado modificaciones en la reserva. Si continúas, los cambios se perderán.',
      etiquetaConfirmar: consecuencia,
      etiquetaCancelar: 'Seguir editando',
      esDestructivo: true,
      icono: Icons.edit_off_outlined,
    );
  }

  Future<void> _volverConConfirmacion() async {
    final confirmar = await _confirmarDescarteSiHayCambios(consecuencia: 'Descartar cambios');
    if (confirmar && mounted) {
      context.go('/espacios/${widget.espacio.id}');
    }
  }

  Future<void> _limpiarConConfirmacion() async {
    final confirmar = await _confirmarDescarteSiHayCambios(consecuencia: 'Limpiar formulario');
    if (confirmar && mounted) {
      _viewModel.limpiar();
      _asistentesController.text = _viewModel.asistentes.toString();
    }
  }

  void _continuarHaciaRevision() {
    if (!_formKey.currentState!.validate()) return;

    final error = _viewModel.validarFormulario();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColores.error,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    final borrador = _viewModel.construirBorradorReserva();

    context.go(
      '/espacios/${widget.espacio.id}/reservar/revision',
      extra: RevisionReservaExtra(
        borrador: borrador,
        duracionHoras: _viewModel.duracionHoras,
        precioBaseCentimos: _viewModel.precioBaseCentimos,
        precioExtras: _viewModel.precioExtrasCentimos,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: !_viewModel.hayCambios,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _volverConConfirmacion();
      },
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final ap = _viewModel.horaApertura.toString().padLeft(2, '0');
          final ci = _viewModel.horaCierre.toString().padLeft(2, '0');

          return Scaffold(
            appBar: AppBar(
              leading: BackButton(onPressed: _volverConConfirmacion),
              title: const Text('Nueva reserva'),
              actions: [
                IconButton(
                  tooltip: 'Limpiar formulario',
                  icon: const Icon(Icons.cleaning_services_outlined),
                  onPressed: _limpiarConConfirmacion,
                ),
              ],
            ),
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    widget.espacio.nombre,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: esOscuro
                          ? Colors.white
                          : AppColores.colorPrincipalOscuro,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.espacio.ubicacion} · Horario permitido: $ap:00 a $ci:00 · '
                    'Tarifa: ${(_viewModel.espacio.precioHoraCentimos / 100).toStringAsFixed(2)} EUR/hora',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: esOscuro
                          ? Colors.white70
                          : AppColores.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Actividad del espacio
                  DropdownButtonFormField<String>(
                    value: widget.espacio.actividades.contains(_viewModel.actividad)
                        ? _viewModel.actividad
                        : (widget.espacio.actividades.isNotEmpty
                            ? widget.espacio.actividades.first
                            : null),
                    decoration: const InputDecoration(
                      labelText: 'Actividad del espacio *',
                      prefixIcon: Icon(Icons.event_available_outlined),
                    ),
                    items: widget.espacio.actividades
                        .map(
                          (act) => DropdownMenuItem(
                            value: act,
                            child: Text(act),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) _viewModel.setActividad(val);
                    },
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Selecciona una actividad' : null,
                  ),
                  const SizedBox(height: 16),

                  // Asistentes
                  TextFormField(
                    controller: _asistentesController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText:
                          'Nº de asistentes * (1 a ${widget.espacio.aforo})',
                      prefixIcon: const Icon(Icons.people_outline),
                      helperText: 'Aforo máximo permitido: ${widget.espacio.aforo}',
                    ),
                    onChanged: (v) {
                      final parsed = int.tryParse(v);
                      if (parsed != null) _viewModel.setAsistentes(parsed);
                    },
                    validator: (v) {
                      final a = int.tryParse(v ?? '');
                      if (a == null || a < 1) return 'Indica un número válido mayor o igual a 1';
                      if (a > widget.espacio.aforo) {
                        return 'Supera el aforo máximo permitido (${widget.espacio.aforo})';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Tarjeta con Fecha, Hora inicio y Hora fin en punto (mismo día)
                  Card(
                    child: Column(
                      children: [
                        Selector(
                          titulo: 'Fecha de la reserva (mismo día)',
                          valor: _formatFecha(_viewModel.fecha),
                          icono: Icons.calendar_month_outlined,
                          onPressed: _seleccionarFecha,
                        ),
                        const Divider(height: 1),
                        Selector(
                          titulo: 'Hora de inicio (en punto)',
                          valor:
                              '${_viewModel.horaInicio.toString().padLeft(2, '0')}:00',
                          icono: Icons.access_time_outlined,
                          onPressed: _seleccionarHoraInicio,
                        ),
                        const Divider(height: 1),
                        Selector(
                          titulo: 'Hora de fin (en punto, posterior)',
                          valor:
                              '${_viewModel.horaFin.toString().padLeft(2, '0')}:00',
                          subtitulo:
                              'Duración: ${_viewModel.duracionHoras} hora${_viewModel.duracionHoras == 1 ? '' : 's'}',
                          icono: Icons.timelapse_outlined,
                          onPressed: _seleccionarHoraFin,
                        ),
                      ],
                    ),
                  ),

                  if (_viewModel.hayConflicto) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColores.error.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColores.error, width: 1.2),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.warning_amber_rounded,
                              color: AppColores.error),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Franja ocupada por otra reserva:',
                                  style: TextStyle(
                                    color: AppColores.error,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _viewModel.descripcionConflicto(),
                                  style: const TextStyle(
                                    color: AppColores.error,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  Text(
                    'Extras disponibles del espacio',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (widget.espacio.serviciosDisponibles.isEmpty)
                    const Text('No hay extras disponibles para este espacio.')
                  else
                    ...widget.espacio.serviciosDisponibles.map(
                      (s) => CheckboxListTile(
                        value: _viewModel.extrasSeleccionados.contains(s.id),
                        title: Text(s.nombre),
                        subtitle: Text(
                          '${s.descripcion} (+${(s.precioCentimos / 100).toStringAsFixed(2)} EUR cobro único)',
                        ),
                        onChanged: (_) => _viewModel.toggleExtra(s.id),
                      ),
                    ),

                  const SizedBox(height: 18),

                  // Desglose dinámico en céntimos
                  Card(
                    color: esOscuro
                        ? const Color.fromRGBO(45, 50, 52, 1)
                        : AppColores.fondoAlternativo,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tarifa base (${_viewModel.duracionHoras}h × ${(_viewModel.espacio.precioHoraCentimos / 100).toStringAsFixed(2)} EUR):',
                              ),
                              Text(
                                '${(_viewModel.precioBaseCentimos / 100).toStringAsFixed(2)} EUR',
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          if (_viewModel.precioExtrasCentimos > 0) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Extras seleccionados (${_viewModel.listaExtrasContratados.length}):',
                                ),
                                Text(
                                  '+ ${(_viewModel.precioExtrasCentimos / 100).toStringAsFixed(2)} EUR',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ],
                          const Divider(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total estimado:',
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                '${(_viewModel.precioTotalCentimos / 100).toStringAsFixed(2)} EUR',
                                style: TextStyle(
                                  color: esOscuro
                                      ? AppColores.colorSecundario
                                      : AppColores.colorPrincipal,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botón Continuar (abre la revisión sin guardar)
                  Boton(
                    texto: 'Continuar a revisión',
                    icono: Icons.arrow_forward,
                    ancho: double.infinity,
                    onPressed: _continuarHaciaRevision,
                  ),
                  const SizedBox(height: 12),

                  // Fila con Limpiar y Volver con confirmación
                  Row(
                    children: [
                      Expanded(
                        child: Boton(
                          texto: 'Limpiar',
                          tipo: TipoBoton.secundario,
                          icono: Icons.cleaning_services_outlined,
                          onPressed: _limpiarConConfirmacion,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Boton(
                          texto: 'Volver',
                          tipo: TipoBoton.secundario,
                          icono: Icons.arrow_back,
                          onPressed: _volverConConfirmacion,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
