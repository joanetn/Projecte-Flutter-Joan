import 'package:flutter/foundation.dart';

class PerfilViewModel extends ChangeNotifier {
  PerfilViewModel({
    required bool modoOscuroInicial,
    required double escalaTextoInicial,
    required this.onCambioPreferencias,
  })  : _modoOscuro = modoOscuroInicial,
        _escalaTexto = _normalizarEscala(escalaTextoInicial);

  // Pasos de escala permitidos (en orden) – 85 %, 100 %, 115 %, 130 %
  static const List<double> pasosEscala = [0.85, 1.0, 1.15, 1.30];

  /// Normaliza cualquier valor recibido al paso más cercano.
  /// Incluye una tolerancia de 0.001 para evitar imprecisiones de punto flotante.
  static double _normalizarEscala(double valor) {
    double masCercano = pasosEscala.first;
    double menorDiferencia = (valor - masCercano).abs();
    for (final paso in pasosEscala) {
      final diff = (valor - paso).abs();
      if (diff < menorDiferencia - 0.001) {
        menorDiferencia = diff;
        masCercano = paso;
      }
    }
    return masCercano;
  }

  bool _modoOscuro;
  double _escalaTexto;
  final void Function(bool modoOscuro, double escalaTexto) onCambioPreferencias;

  bool get modoOscuro => _modoOscuro;
  double get escalaTexto => _escalaTexto;

  // Los botones + / – están activos mientras no se esté ya en el extremo del rango.
  bool get puedeAumentar => _escalaTexto < pasosEscala.last - 0.0001;
  bool get puedeDisminuir => _escalaTexto > pasosEscala.first + 0.0001;

  void setModoOscuro(bool valor) {
    if (_modoOscuro != valor) {
      _modoOscuro = valor;
      onCambioPreferencias(_modoOscuro, _escalaTexto);
      notifyListeners();
    }
  }

  void setEscalaTexto(double valor) {
    final normalizado = _normalizarEscala(valor);
    if ((_escalaTexto - normalizado).abs() > 0.001) {
      _escalaTexto = normalizado;
      onCambioPreferencias(_modoOscuro, _escalaTexto);
      notifyListeners();
    }
  }

  void aumentarEscala() {
    final indiceActual = pasosEscala.indexOf(_escalaTexto);
    if (indiceActual >= 0 && indiceActual < pasosEscala.length - 1) {
      setEscalaTexto(pasosEscala[indiceActual + 1]);
    }
  }

  void disminuirEscala() {
    final indiceActual = pasosEscala.indexOf(_escalaTexto);
    if (indiceActual > 0) {
      setEscalaTexto(pasosEscala[indiceActual - 1]);
    }
  }
}
