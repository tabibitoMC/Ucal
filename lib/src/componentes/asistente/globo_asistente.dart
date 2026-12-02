// El globo flotante de Gemini (abajo a la derecha): la carita de Gemi.
// Al tocarlo abre el panel. Mientras Gemini trabaja, Gemi pone cara de
// pensar con una nubecita de "…"; al terminar, salta contento.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_asistente.dart';
import '../../estado/estado_navegacion.dart';
import '../../tema/colores.dart';
import 'avatar_gemini.dart';

class GloboAsistente extends StatelessWidget {
  const GloboAsistente({super.key});

  @override
  Widget build(BuildContext context) {
    final ocupado = context.select<EstadoAsistente, bool>((estado) => estado.ocupado);

    return Tooltip(
      message: ocupado ? 'Gemini está pensando…' : 'Asistente Gemini',
      child: GestureDetector(
        onTap: () => context.read<EstadoNavegacion>().alternarAsistente(),
        child: Container(
          width: 66,
          height: 66,
          padding: const EdgeInsets.all(3), // el aro de color de Gemini
          decoration: BoxDecoration(
            gradient: ColoresUcal.degradadoGemini,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: ColoresUcal.geminiVioleta.withValues(alpha: 0.4),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Container(
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: AvatarGemini(tamano: 54, pensando: ocupado, conBurbuja: true),
          ),
        ),
      ),
    );
  }
}
