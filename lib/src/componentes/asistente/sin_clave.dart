// Lo que muestra el panel cuando todavía no hay clave de Gemini.

import 'package:material_ui/material_ui.dart';

import '../comunes/estado_vacio.dart';
import 'dialogo_clave_api.dart';

class SinClave extends StatelessWidget {
  const SinClave({super.key});

  @override
  Widget build(BuildContext context) {
    return EstadoVacio(
      icono: Icons.key_outlined,
      titulo: 'Falta tu clave de Gemini',
      mensaje: 'Ucal funciona sin IA, pero para usar el asistente necesitas '
          'una clave gratuita de Google AI Studio.',
      accion: FilledButton.icon(
        icon: const Icon(Icons.vpn_key_outlined),
        label: const Text('Ingresar clave'),
        onPressed: () => mostrarDialogoClaveApi(context),
      ),
    );
  }
}
