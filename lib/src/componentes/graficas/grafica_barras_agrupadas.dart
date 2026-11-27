// Barras agrupadas: por cada categoría del eje X, una barra de cada color.

import 'package:backend/backend.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'estilo_graficas.dart';
import 'leyenda.dart';

class GraficaBarrasAgrupadas extends StatelessWidget {
  final List<String> etiquetas;
  final List<SerieGrafica> series;
  final String tituloEjeX;
  final String tituloEjeY;

  const GraficaBarrasAgrupadas({
    super.key,
    required this.etiquetas,
    required this.series,
    this.tituloEjeX = '',
    this.tituloEjeY = '',
  });

  @override
  Widget build(BuildContext context) {
    final grupos = <BarChartGroupData>[];
    final todasLasAlturas = <double>[];

    for (var categoria = 0; categoria < etiquetas.length; categoria++) {
      // Una barra por serie dentro de este grupo.
      final barras = <BarChartRodData>[];
      for (var s = 0; s < series.length; s++) {
        final altura = series[s].valores[categoria];
        todasLasAlturas.add(altura);
        barras.add(
          BarChartRodData(
            toY: altura,
            color: colorDeSerie(s),
            width: 16,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        );
      }
      grupos.add(BarChartGroupData(x: categoria, barRods: barras, barsSpace: 4));
    }

    final nombres = <String>[];
    for (final serie in series) {
      nombres.add(serie.nombre);
    }

    return Column(
      children: [
        Leyenda(nombres: nombres),
        const SizedBox(height: 12),
        Expanded(
          child: BarChart(
            BarChartData(
              barGroups: grupos,
              maxY: techoDelEje(todasLasAlturas),
              alignment: BarChartAlignment.spaceAround,
              gridData: cuadriculaSuave(),
              borderData: sinBorde(),
              titlesData: FlTitlesData(
                topTitles: sinTitulos(),
                rightTitles: sinTitulos(),
                leftTitles: ejeNumerico(titulo: tituloEjeY),
                bottomTitles: ejeDeCategorias(etiquetas, titulo: tituloEjeX),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
