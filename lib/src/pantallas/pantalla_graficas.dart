// Pantalla "Gráficas" (como el "Generador de gráficos" de SPSS):
// tarjetas con cada tipo de gráfica, agrupadas por categoría.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/analisis/dialogo_analisis.dart';
import '../componentes/comunes/estado_vacio.dart';
import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';
import '../tema/colores.dart';
import '../tema/tema_ucal.dart';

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
};

const _coloresPorCategoria = {
  'Categorías': ColoresUcal.primario,
  'Distribución': ColoresUcal.violeta,
  'Relación y normalidad': ColoresUcal.ambar,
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

    // Agrupamos por categoría, en el orden del catálogo.
    final porCategoria = <String, List<DefinicionAnalisis>>{};
    for (final grafica in catalogoDeGraficas) {
      porCategoria.putIfAbsent(grafica.categoria, () => []);
      porCategoria[grafica.categoria]!.add(grafica);
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Elige un tipo de gráfica. Si no sabes cuál usar, pídele consejo a Gemini.',
          style: TextStyle(color: ColoresUcal.textoSuave),
        ),
        const SizedBox(height: 20),
        for (final categoria in porCategoria.keys) ...[
          Text(categoria, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final grafica in porCategoria[categoria]!)
                _TarjetaGrafica(
                  grafica: grafica,
                  color: _coloresPorCategoria[categoria] ?? ColoresUcal.primario,
                ),
            ],
          ),
          const SizedBox(height: 26),
        ],
      ],
    );
  }
}

class _TarjetaGrafica extends StatelessWidget {
  final DefinicionAnalisis grafica;
  final Color color;

  const _TarjetaGrafica({required this.grafica, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: Material(
        color: ColoresUcal.tarjeta,
        borderRadius: BorderRadius.circular(radioTarjeta),
        child: InkWell(
          borderRadius: BorderRadius.circular(radioTarjeta),
          onTap: () => mostrarDialogoAnalisis(context, grafica, esGrafica: true),
          child: Container(
            height: 160,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radioTarjeta),
              border: Border.all(color: ColoresUcal.borde),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_iconosPorGrafica[grafica.id] ?? Icons.insert_chart_outlined, color: color),
                ),
                const SizedBox(height: 12),
                Text(grafica.nombre, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Expanded(
                  child: Text(
                    grafica.descripcion,
                    overflow: TextOverflow.fade,
                    style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 12.5, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
