// La pregunta de ejemplo de un análisis o gráfica, en gris y cursiva.
// Sirve para saber cuándo usarlo: "¿A más horas de estudio, mejor nota?"

import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';

class PreguntaDeEjemplo extends StatelessWidget {
  final String pregunta;

  const PreguntaDeEjemplo({super.key, required this.pregunta});

  @override
  Widget build(BuildContext context) {
    if (pregunta.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.chat_bubble_outline, size: 13, color: ColoresUcal.textoSuave),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            pregunta,
            style: const TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: ColoresUcal.textoSuave,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
