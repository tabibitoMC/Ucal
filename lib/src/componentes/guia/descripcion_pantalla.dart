// La frase corta, en gris, que aparece arriba de cada pantalla
// diciendo para qué sirve.

import 'package:material_ui/material_ui.dart';

import '../../estado/estado_navegacion.dart';
import '../../guia/textos_guia.dart';
import '../../tema/colores.dart';
import 'tutorial_pantalla.dart';

class DescripcionPantalla extends StatelessWidget {
  final Pagina pagina;

  const DescripcionPantalla({super.key, required this.pagina});

  @override
  Widget build(BuildContext context) {
    final guia = guiasDePantallas[pagina]!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: ColoresUcal.primarioSuave.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: ColoresUcal.primarioOscuro),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              guia.descripcion,
              style: const TextStyle(fontSize: 13, color: ColoresUcal.textoSuave, height: 1.35),
            ),
          ),
          TextButton(
            onPressed: () => mostrarTutorial(context, pagina),
            child: const Text('Ver guía'),
          ),
        ],
      ),
    );
  }
}
