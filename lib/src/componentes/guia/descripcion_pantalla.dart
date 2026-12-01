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

    // Una línea de texto sobre el papel, sin caja: se lee como la nota al
    // margen de un cuaderno, no como un aviso.
    final texto = Text(
      guia.descripcion,
      style: const TextStyle(fontSize: 14, color: ColoresUcal.textoSuave, height: 1.45),
    );
    final botonGuia = TextButton.icon(
      onPressed: () => mostrarTutorial(context, pagina),
      icon: const Icon(Icons.help_outline, size: 18),
      label: const Text('Ver guía'),
    );

    // En celular el botón va debajo, para que el texto tenga todo el ancho.
    final esAngosta = MediaQuery.sizeOf(context).width < 600;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 3, color: ColoresUcal.primario),
          const SizedBox(width: 14),
          Expanded(
            child: esAngosta
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [texto, botonGuia],
                  )
                : Row(
                    children: [
                      Expanded(child: texto),
                      const SizedBox(width: 12),
                      botonGuia,
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
