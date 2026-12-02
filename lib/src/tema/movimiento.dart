// Reglas de movimiento de Ucal: cuándo se anima y cuánto dura.

import 'dart:io';

import 'package:material_ui/material_ui.dart';

/// Las animaciones que nunca terminan (el avatar de Gemini respirando y
/// parpadeando) se apagan en las pruebas automáticas: ahí Flutter espera a
/// que "todo se quede quieto" y una animación infinita no lo deja terminar.
final bool movimientoContinuoPermitido = !Platform.environment.containsKey('FLUTTER_TEST');

/// true si el sistema pidió reducir animaciones (accesibilidad) o si estamos
/// en una prueba automática.
bool sinMovimiento(BuildContext context) {
  return MediaQuery.of(context).disableAnimations || !movimientoContinuoPermitido;
}

/// Duraciones usadas en toda la app, para que todo se mueva al mismo ritmo.
class Duraciones {
  static const corta = Duration(milliseconds: 220);
  static const media = Duration(milliseconds: 420);
  static const entrada = Duration(milliseconds: 650);
}
