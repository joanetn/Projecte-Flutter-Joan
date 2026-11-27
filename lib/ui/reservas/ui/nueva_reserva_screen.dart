import 'package:flutter/material.dart';

import '../../../domain/models/espacio.dart';
import '../../core/app_contenedor.dart';
import '../../core/ui/button.dart';
import '../../core/ui/tema_app.dart';
import '../viewmodel/nueva_reserva_viewmodel.dart';
import 'reserva_confirmada_screen.dart';

class NuevaReservaScreen extends StatefulWidget {
  const NuevaReservaScreen({
    super.key,
    required this.espacio,
    this.onReservaCompletada,
  });

  final Espacio espacio;
  final VoidCallback? onReservaCompletada;

  @override
  State<NuevaReservaScreen> createState() => _NuevaReservaScreenState();
}

class _NuevaReservaScreenState extends State<NuevaReservaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _asistentesController = TextEditingController(text: '1');
  final _actividadController = TextEditingController();
  late final NuevaReservaViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = NuevaReservaViewModel(
      espacio: widget.espacio,
      repository: AppContenedor.instancia.reservasRepository,
    );
  }

  @override
  void dispose() {
    _asistentesController.dispose();
    _actividadController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFechaInicio() async {
    final fecha = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _viewModel.fechaInicio,
      locale: const Locale('es', 'ES'),
      selectableDayPredicate: (d) => _viewModel.esDiaHabil(d),
    );
    if (fecha != null && mounted) {
      _viewModel.setFechaInicio(fecha);
    }
  }

  Future<void> _seleccionarFechaFin() async {
    final fecha = await showDatePicker(
      context: context,
      firstDate: _viewModel.fechaInicio,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _viewModel.fechaFin.isBefore(_viewModel.fechaInicio)
          ? _viewModel.fechaInicio
          : _viewModel.fechaFin,
      locale: const Locale('es', 'ES'),
      selectableDayPredicate: (d) =>
          !d.isBefore(_viewModel.fechaInicio) && _viewModel.esDiaHabil(d),
    );
    if (fecha != null && mounted) {
      _viewModel.setFechaFin(fecha);
    }
  }

  Future<void> _seleccionarHora() async {
    final horas = _viewModel.horasInicioDisponibles;
    final hora = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(
          'Hora de inicio\n'
          '(permitido ${_viewModel.horaApertura.toString().padLeft(2, '0')}:00 – '
          '${_viewModel.horaCierre.toString().padLeft(2, '0')}:00)',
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

  Future<void> _seleccionarDuracion() async {
    final duracion = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Duración diaria (horas exactas)'),
        children: _viewModel.duracionesPosibles
            .map(
              (v) => SimpleDialogOption(
                onPressed: () => Navigator.of(ctx).pop(v),
                child: Text('$v hora${v == 1 ? '' : 's'} por jornada'),
              ),
            )
            .toList(),
      ),
    );
    if (duracion != null) _viewModel.setDuracion(duracion);
  }

  String _formatFecha(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _confirmar() {
    if (!_formKey.currentState!.validate()) return;

    final actividad = _actividadController.text.trim();
    if (actividad.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes indicar la actividad de la reserva.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_viewModel.tieneDiasCerradosEnRango) {
      final diaCerrado = _viewModel.primerDiaCerradoEnRango ?? 'un día del rango';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${widget.espacio.nombre} permanece cerrado en $diaCerrado.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!_viewModel.franjaValida) {
      final ap = _viewModel.horaApertura.toString().padLeft(2, '0');
      final ci = _viewModel.horaCierre.toString().padLeft(2, '0');
      final ini = _viewModel.horaInicio.toString().padLeft(2, '0');
      final fin = _viewModel.horaFin.toString().padLeft(2, '0');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Franja $ini:00–$fin:00 inválida. '
            'El horario para estas fechas es de $ap:00 a $ci:00.',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }

    if (_viewModel.hayConflicto) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Franja no disponible por conflicto con otra reserva: ${_viewModel.descripcionConflicto()}',
          ),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 6),
        ),
      );
      return;
    }

    final asistentes = int.parse(_asistentesController.text.trim());
    final reservaCreada = _viewModel.confirmarReserva(
      actividad: actividad,
      asistentes: asistentes,
    );

    widget.onReservaCompletada?.call();

    if (!mounted) return;
    final nav = Navigator.of(context);
    nav.pushReplacement(
      MaterialPageRoute(
        builder: (_) => ReservaConfirmadaScreen(
          reserva: reservaCreada,
          duracionHoras: _viewModel.duracion,
          precioBaseCentimos: _viewModel.precioBaseEspacioCentimos,
          precioServiciosCentimos: _viewModel.precioServiciosCentimos,
          numeroDias: _viewModel.numeroDias,
          onVolverInicio: () => nav.popUntil((r) => r.isFirst),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final esOscuro = theme.brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final ap = _viewModel.horaApertura.toString().padLeft(2, '0');
        final ci = _viewModel.horaCierre.toString().padLeft(2, '0');
        final esMismoDia = _viewModel.fechaInicio.year == _viewModel.fechaFin.year &&
            _viewModel.fechaInicio.month == _viewModel.fechaFin.month &&
            _viewModel.fechaInicio.day == _viewModel.fechaFin.day;

        return Scaffold(
          appBar: AppBar(title: const Text('Nueva reserva')),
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
                  '${widget.espacio.ubicacion} · Horario permitido: $ap:00 a $ci:00',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: esOscuro
                        ? Colors.white70
                        : AppColores.textoSecundario,
                  ),
                ),
                const SizedBox(height: 20),

                TextFormField(
                  controller: _actividadController,
                  decoration: const InputDecoration(
                    labelText: 'Actividad prevista *',
                    prefixIcon: Icon(Icons.event_note_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Indica la actividad' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _asistentesController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText:
                        'Nº de asistentes (máx. ${widget.espacio.aforo})',
                    prefixIcon: const Icon(Icons.people_outline),
                  ),
                  validator: (v) {
                    final a = int.tryParse(v ?? '');
                    if (a == null || a < 1) return 'Indica un número válido';
                    if (a > widget.espacio.aforo) {
                      return 'Supera el aforo máximo (${widget.espacio.aforo})';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                Card(
                  child: Column(
                    children: [
                      _Selector(
                        titulo: 'Fecha de inicio',
                        valor: _formatFecha(_viewModel.fechaInicio),
                        icono: Icons.calendar_month_outlined,
                        onPressed: _seleccionarFechaInicio,
                      ),
                      const Divider(height: 1),
                      _Selector(
                        titulo: 'Fecha de fin',
                        valor: _formatFecha(_viewModel.fechaFin),
                        icono: Icons.calendar_today_outlined,
                        onPressed: _seleccionarFechaFin,
                        subtitulo: esMismoDia
                            ? 'Reserva de 1 sola jornada'
                            : '${_viewModel.numeroDias} días de reserva consecutiva',
                      ),
                      const Divider(height: 1),
                      _Selector(
                        titulo: 'Hora de inicio (cada jornada)',
                        valor:
                            '${_viewModel.horaInicio.toString().padLeft(2, '0')}:00',
                        icono: Icons.access_time_outlined,
                        onPressed: _seleccionarHora,
                      ),
                      const Divider(height: 1),
                      _Selector(
                        titulo: 'Duración (cada jornada)',
                        valor:
                            '${_viewModel.duracion} hora${_viewModel.duracion == 1 ? '' : 's'} '
                            '(hasta las ${_viewModel.horaFin.toString().padLeft(2, '0')}:00)',
                        icono: Icons.timelapse_outlined,
                        onPressed: _seleccionarDuracion,
                      ),
                    ],
                  ),
                ),

                if (_viewModel.hayConflicto) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.red, width: 1.2),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: Colors.red),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Franja horaria ya ocupada:',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _viewModel.descripcionConflicto(),
                                style: const TextStyle(
                                  color: Colors.red,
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

                const SizedBox(height: 18),
                Text(
                  'Servicios adicionales disponibles',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (widget.espacio.serviciosDisponibles.isEmpty)
                  const Text('No hay servicios adicionales para este espacio.')
                else
                  ...widget.espacio.serviciosDisponibles.map(
                    (s) => CheckboxListTile(
                      value:
                          _viewModel.serviciosSeleccionados.contains(s.id),
                      title: Text(s.nombre),
                      subtitle: Text(
                        '${s.descripcion} '
                        '(+${(s.precioCentimos / 100).toStringAsFixed(2)} EUR${_viewModel.numeroDias > 1 ? '/día' : ''})',
                      ),
                      onChanged: (_) => _viewModel.toggleServicio(s.id),
                    ),
                  ),

                const SizedBox(height: 16),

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
                              _viewModel.numeroDias > 1
                                  ? 'Alquiler base (${_viewModel.duracion}h/día × ${_viewModel.numeroDias} días):'
                                  : 'Alquiler base (${_viewModel.duracion}h):',
                            ),
                            Text(
                              '${(_viewModel.precioBaseEspacioCentimos / 100).toStringAsFixed(2)} EUR',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        if (_viewModel.precioServiciosCentimos > 0) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _viewModel.numeroDias > 1
                                    ? 'Servicios extra (${_viewModel.numeroDias} días):'
                                    : 'Servicios extra:',
                              ),
                              Text(
                                '+ ${(_viewModel.precioServiciosCentimos / 100).toStringAsFixed(2)} EUR',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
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
                Boton(
                  texto: 'Confirmar solicitud simulada',
                  icono: Icons.check_circle_outline,
                  ancho: double.infinity,
                  onPressed: _confirmar,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Selector extends StatelessWidget {
  const _Selector({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.onPressed,
    this.subtitulo,
  });

  final String titulo;
  final String valor;
  final IconData icono;
  final VoidCallback onPressed;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icono, color: AppColores.colorPrincipal),
      title: Text(titulo, style: const TextStyle(fontSize: 13)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(valor,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.bold)),
          if (subtitulo != null)
            Text(subtitulo!,
                style: const TextStyle(
                    fontSize: 12, color: AppColores.textoSecundario)),
        ],
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onPressed,
    );
  }
}
