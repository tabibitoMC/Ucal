// Gráfica de barras: una barra por categoría (frecuencias o medias por grupo).

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'estilo_graficas.dart';

class GraficaBarras extends StatelessWidget {
  final List<String> etiquetas;
  final List<double> alturas;

  const GraficaBarras({super.key, required this.etiquetas, required this.alturas});

  @override
  Widget build(BuildContext context) {
    final grupos = <BarChartGroupData>[];

    for (var i = 0; i < alturas.length; i++) {
      // Cada barra con un color de la serie, para que se distingan.
      final color = ColoresUcal.serieGraficas[i % ColoresUcal.serieGraficas.length];

      grupos.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: alturas[i],
              color: color,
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
          leftTitles: titulosEjeY(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (valor, meta) {
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    _recortar(etiquetas[valor.toInt()]),
                    style: estiloEjes,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Etiquetas largas se recortan para que no se encimen.
  String _recortar(String texto) {
    if (texto.length <= 10) {
      return texto;
    }
    return '${texto.substring(0, 9)}…';
  }
}
