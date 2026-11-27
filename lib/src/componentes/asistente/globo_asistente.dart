// El globo flotante de Gemini (abajo a la derecha). Al tocarlo abre el panel.
// Mientras Gemini trabaja, el globo gira para que se note que está ocupado.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_asistente.dart';
import '../../estado/estado_navegacion.dart';
import '../../tema/colores.dart';

class GloboAsistente extends StatelessWidget {
  const GloboAsistente({super.key});

  @override
  Widget build(BuildContext context) {
    final ocupado = context.select<EstadoAsistente, bool>((estado) => estado.ocupado);

    return Tooltip(
      message: 'Asistente Gemini',
      child: GestureDetector(
        onTap: () => context.read<EstadoNavegacion>().alternarAsistente(),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: ColoresUcal.degradadoGemini,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: ColoresUcal.geminiVioleta.withValues(alpha: 0.45),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (ocupado)
                const SizedBox(
                  width: 52,
                  height: 52,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white70),
                ),
              const Icon(Icons.auto_awesome, color: Colors.white, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}
