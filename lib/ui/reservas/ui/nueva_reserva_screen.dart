import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/models/espacio.dart';
import '../../core/app_contenedor.dart';
import '../../core/ui/dialogo_confirmacion.dart';
import '../../core/ui/tema_app.dart';
import '../viewmodel/nueva_reserva_viewmodel.dart';
import 'components/nueva_reserva/nueva_reserva_acciones.dart';
import 'components/nueva_reserva/nueva_reserva_conflicto.dart';
import 'components/nueva_reserva/nueva_reserva_datos_form.dart';
import 'components/nueva_reserva/nueva_reserva_encabezado.dart';
import 'components/nueva_reserva/nueva_reserva_extras.dart';
import 'components/nueva_reserva/nueva_reserva_horario_card.dart';
import 'components/nueva_reserva/nueva_reserva_precio_card.dart';
import 'reserva_confirmada_screen.dart';

class NuevaReservaScreen extends StatefulWidget {
  const NuevaReservaScreen({super.key, required this.espacio});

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

  String _formatFecha(DateTime fecha) =>
      '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

  Future<bool> _confirmarDescarteSiHayCambios({
    required String consecuencia,
  }) async {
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
    final confirmar = await _confirmarDescarteSiHayCambios(
      consecuencia: 'Descartar cambios',
    );
    if (confirmar && mounted) {
      context.go('/espacios/${widget.espacio.id}');
    }
  }

  Future<void> _limpiarConConfirmacion() async {
    final confirmar = await _confirmarDescarteSiHayCambios(
      consecuencia: 'Limpiar formulario',
    );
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

  void _cambiarAsistentes(String valor) {
    final asistentes = int.tryParse(valor);
    if (asistentes != null) _viewModel.setAsistentes(asistentes);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_viewModel.hayCambios,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await _volverConConfirmacion();
      },
      child: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          final apertura = _viewModel.horaApertura.toString().padLeft(2, '0');
          final cierre = _viewModel.horaCierre.toString().padLeft(2, '0');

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
                  NuevaReservaEncabezado(
                    espacio: widget.espacio,
                    horaApertura: apertura,
                    horaCierre: cierre,
                  ),
                  const SizedBox(height: 20),
                  NuevaReservaDatosForm(
                    espacio: widget.espacio,
                    actividad: _viewModel.actividad,
                    onActividadChanged: _viewModel.setActividad,
                    asistentesController: _asistentesController,
                    onAsistentesChanged: _cambiarAsistentes,
                  ),
                  const SizedBox(height: 20),
                  NuevaReservaHorarioCard(
                    fecha: _formatFecha(_viewModel.fecha),
                    horaInicio:
                        '${_viewModel.horaInicio.toString().padLeft(2, '0')}:00',
                    horaFin:
                        '${_viewModel.horaFin.toString().padLeft(2, '0')}:00',
                    duracionHoras: _viewModel.duracionHoras,
                    onSeleccionarFecha: _seleccionarFecha,
                    onSeleccionarHoraInicio: _seleccionarHoraInicio,
                    onSeleccionarHoraFin: _seleccionarHoraFin,
                  ),
                  if (_viewModel.hayConflicto) ...[
                    const SizedBox(height: 14),
                    NuevaReservaConflicto(
                      descripcion: _viewModel.descripcionConflicto(),
                    ),
                  ],
                  const SizedBox(height: 20),
                  NuevaReservaExtras(
                    espacio: widget.espacio,
                    extrasSeleccionados: _viewModel.extrasSeleccionados,
                    onToggle: _viewModel.toggleExtra,
                  ),
                  const SizedBox(height: 18),
                  NuevaReservaPrecioCard(
                    duracionHoras: _viewModel.duracionHoras,
                    precioHoraCentimos: _viewModel.espacio.precioHoraCentimos,
                    precioBaseCentimos: _viewModel.precioBaseCentimos,
                    cantidadExtras: _viewModel.listaExtrasContratados.length,
                    precioExtrasCentimos: _viewModel.precioExtrasCentimos,
                    precioTotalCentimos: _viewModel.precioTotalCentimos,
                  ),
                  const SizedBox(height: 24),
                  NuevaReservaAcciones(
                    onContinuar: _continuarHaciaRevision,
                    onLimpiar: _limpiarConConfirmacion,
                    onVolver: _volverConConfirmacion,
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
