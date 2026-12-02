// Visor de resultados: una tarjeta por análisis, el más reciente arriba.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/comunes/estado_vacio.dart';
import '../componentes/guia/descripcion_pantalla.dart';
import '../componentes/resultados/tarjeta_resultado.dart';
import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';
import '../servicios/exportar_informe.dart';
import '../tema/colores.dart';

class PantallaResultados extends StatelessWidget {
  const PantallaResultados({super.key});

  @override
  Widget build(BuildContext context) {
    final resultados = context.watch<EstadoProyecto>().resultados;

    if (resultados.isEmpty) {
      return EstadoVacio(
        icono: Icons.insert_chart_outlined,
        titulo: 'Sin resultados todavía',
        mensaje: 'Los análisis que ejecutes aparecerán aquí con sus tablas, '
            'gráficas y la solución paso a paso.',
        accion: FilledButton(
          onPressed: () => context.read<EstadoNavegacion>().irA(Pagina.analisis),
          child: const Text('Hacer un análisis'),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 110), // abajo: espacio para el globo de Gemini
      children: [
        const DescripcionPantalla(pagina: Pagina.resultados),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text('Exportar a Word'),
              onPressed: () => exportarInformeWord(context),
            ),
            Text(
              '${resultados.length} resultado(s): tablas, gráficas, interpretación y pasos, listos para tu informe.',
              style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 13),
            ),
          ],
        ),
        for (final resultado in resultados) ...[
          const SizedBox(height: 20),
          // La llave evita que una tarjeta "herede" el estado de otra al borrar.
          TarjetaResultado(key: ObjectKey(resultado), resultado: resultado),
        ],
      ],
    );
  }
}
