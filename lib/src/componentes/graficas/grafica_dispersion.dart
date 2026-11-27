// Diagrama de dispersión: un punto por caso, para ver la relación entre X e Y.

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'estilo_graficas.dart';

class GraficaDispersion extends StatelessWidget {
  final List<double> valoresX;
  final List<double> valoresY;

  const GraficaDispersion({super.key, required this.valoresX, required this.valoresY});

  @override
  Widget build(BuildContext context) {
    final puntos = <ScatterSpot>[];

    for (var i = 0; i < valoresX.length; i++) {
      puntos.add(
        ScatterSpot(
          valoresX[i],
          valoresY[i],
          dotPainter: FlDotCirclePainter(
            radius: 5,
            color: ColoresUcal.primario.withValues(alpha: 0.75),
          ),
        ),
      );
    }

    return ScatterChart(
      ScatterChartData(
        scatterSpots: puntos,
        gridData: cuadriculaSuave(),
        borderData: FlBorderData(
          show: true,
          border: const Border(
            left: BorderSide(color: ColoresUcal.borde),
            bottom: BorderSide(color: ColoresUcal.borde),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: sinTitulos(),
          rightTitles: sinTitulos(),
          leftTitles: titulosEjeY(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 28, getTitlesWidget: textoEjeY),
          ),
        ),
      ),
    );
  }
}
