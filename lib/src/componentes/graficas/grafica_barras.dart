// Gráfica de barras: una barra por categoría (frecuencias o medias por grupo).

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'estilo_graficas.dart';

class GraficaBarras extends StatelessWidget {
  final List<String> etiquetas;
  final List<double> alturas;
  final String tituloEjeX;
  final String tituloEjeY;

  const GraficaBarras({
    super.key,
    required this.etiquetas,
    required this.alturas,
    this.tituloEjeX = '',
    this.tituloEjeY = '',
  });

  @override
  Widget build(BuildContext context) {
    final grupos = <BarChartGroupData>[];

    for (var i = 0; i < alturas.length; i++) {
      grupos.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: alturas[i],
              color: colorDeSerie(i), // cada barra con su color, para distinguirlas
              width: 26,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        barGroups: grupos,
        maxY: techoDelEje(alturas),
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
    );
  }
}
