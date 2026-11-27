// Gráfico de líneas (polígono de frecuencias): un punto por categoría,
// unidos por una línea, con el área de abajo suavemente coloreada.

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'estilo_graficas.dart';

class GraficaLineas extends StatelessWidget {
  final List<String> etiquetas;
  final List<double> valores;
  final String tituloEjeX;
  final String tituloEjeY;

  const GraficaLineas({
    super.key,
    required this.etiquetas,
    required this.valores,
    this.tituloEjeX = '',
    this.tituloEjeY = '',
  });

  @override
  Widget build(BuildContext context) {
    // El eje X va de 0 a n-1: una posición por categoría.
    final puntos = <FlSpot>[];
    for (var i = 0; i < valores.length; i++) {
      puntos.add(FlSpot(i.toDouble(), valores[i]));
    }

    return LineChart(
      LineChartData(
        minX: -0.3,
        maxX: valores.length - 0.7,
        minY: 0,
        maxY: techoDelEje(valores),
        gridData: cuadriculaSuave(),
        borderData: bordeDeEjes(),
        lineBarsData: [
          LineChartBarData(
            spots: puntos,
            color: ColoresUcal.primario,
            barWidth: 3,
            dotData: FlDotData(
              getDotPainter: (punto, porcentaje, linea, indice) => FlDotCirclePainter(
                radius: 5,
                color: Colors.white,
                strokeWidth: 2.5,
                strokeColor: ColoresUcal.primario,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: ColoresUcal.primario.withValues(alpha: 0.12),
            ),
          ),
        ],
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
