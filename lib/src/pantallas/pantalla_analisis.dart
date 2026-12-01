// Pantalla "Estadísticas": el índice de análisis del catálogo, agrupados por categoría.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/analisis/dialogo_analisis.dart';
import '../componentes/comunes/estado_vacio.dart';
import '../componentes/guia/descripcion_pantalla.dart';
import '../componentes/analisis/indice_catalogo.dart';
import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';

const _iconosPorAnalisis = {
  'descriptivos': Icons.query_stats,
  'frecuencias': Icons.bar_chart,
  'prueba_t': Icons.compare_arrows,
  'correlacion': Icons.scatter_plot_outlined,
  'anova': Icons.stacked_bar_chart,
  'chi_cuadrado': Icons.grid_view,
  'tabla_intervalos': Icons.table_rows_outlined,
  'posicion': Icons.align_vertical_bottom,
  'descriptivos_grupo': Icons.groups_outlined,
  'regresion': Icons.trending_up,
};

class PantallaAnalisis extends StatelessWidget {
  const PantallaAnalisis({super.key});

  @override
  Widget build(BuildContext context) {
    final datos = context.watch<EstadoProyecto>().datos;

    if (datos.estaVacio) {
      return EstadoVacio(
        icono: Icons.functions,
        titulo: 'Primero necesitas datos',
        mensaje: 'Carga o escribe datos en la Vista de datos para poder analizarlos.',
        accion: FilledButton(
          onPressed: () => context.read<EstadoNavegacion>().irA(Pagina.datos),
          child: const Text('Ir a la Vista de datos'),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 96),
      children: [
        const DescripcionPantalla(pagina: Pagina.analisis),
        const SizedBox(height: 24),
        IndiceCatalogo(
          catalogo: catalogoDeAnalisis,
          iconos: _iconosPorAnalisis,
          alElegir: (definicion) => mostrarDialogoAnalisis(context, definicion),
        ),
      ],
    );
  }
}
