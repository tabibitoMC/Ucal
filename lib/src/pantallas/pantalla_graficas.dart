// Pantalla "Gráficas" (como el "Generador de gráficos" de SPSS):
// el índice de tipos de gráfica, agrupados por categoría.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/analisis/dialogo_analisis.dart';
import '../componentes/comunes/estado_vacio.dart';
import '../componentes/guia/descripcion_pantalla.dart';
import '../componentes/analisis/indice_catalogo.dart';
import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';

const _iconosPorGrafica = {
  'barras': Icons.bar_chart,
  'barras_agrupadas': Icons.stacked_bar_chart,
  'circular': Icons.pie_chart_outline,
  'anillo': Icons.donut_large,
  'lineas': Icons.show_chart,
  'histograma': Icons.equalizer,
  'caja': Icons.candlestick_chart_outlined,
  'medias': Icons.leaderboard_outlined,
  'dispersion': Icons.scatter_plot_outlined,
  'qq': Icons.trending_up,
  'pp': Icons.timeline,
  'poligono': Icons.multiline_chart,
  'ojiva': Icons.ssid_chart,
  'barras_3d': Icons.view_in_ar_outlined,
  'dispersion_3d': Icons.bubble_chart_outlined,
};

class PantallaGraficas extends StatelessWidget {
  const PantallaGraficas({super.key});

  @override
  Widget build(BuildContext context) {
    final datos = context.watch<EstadoProyecto>().datos;

    if (datos.estaVacio) {
      return EstadoVacio(
        icono: Icons.pie_chart_outline,
        titulo: 'Primero necesitas datos',
        mensaje: 'Carga o escribe datos en la Vista de datos para poder graficarlos.',
        accion: FilledButton(
          onPressed: () => context.read<EstadoNavegacion>().irA(Pagina.datos),
          child: const Text('Ir a la Vista de datos'),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 96),
      children: [
        const DescripcionPantalla(pagina: Pagina.graficas),
        const SizedBox(height: 24),
        IndiceCatalogo(
          catalogo: catalogoDeGraficas,
          iconos: _iconosPorGrafica,
          alElegir: (definicion) => mostrarDialogoAnalisis(context, definicion, esGrafica: true),
        ),
      ],
    );
  }
}
