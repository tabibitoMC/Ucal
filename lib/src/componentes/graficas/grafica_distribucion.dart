// Gráfica de una distribución de probabilidad con la zona pedida pintada.
//   - Discreta (binomial, Poisson): una barra por cada valor de k.
//   - Continua (normal): la campana, con el área de la consulta sombreada.
// Lo que NO entra en la probabilidad se dibuja pálido, para que salte a
// la vista qué parte se está sumando.

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'estilo_graficas.dart';

class GraficaDistribucion extends StatelessWidget {
  final List<String> etiquetas;
  final List<double> alturas;
  final List<bool> resaltadas;
  final bool curvaContinua;
  final String tituloEjeX;
  final String tituloEjeY;

  const GraficaDistribucion({
    super.key,
    required this.etiquetas,
    required this.alturas,
    required this.resaltadas,
    required this.curvaContinua,
    this.tituloEjeX = '',
    this.tituloEjeY = '',
  });

  /// Con muchos valores en el eje X, solo se escribe uno de cada tantos.
  int get _cadaCuantasEtiquetas {
    if (curvaContinua) {
      return 20;
    }
    return (etiquetas.length / 15).ceil().clamp(1, 1000);
  }

  @override
  Widget build(BuildContext context) {
    final titulos = FlTitlesData(
      topTitles: sinTitulos(),
      rightTitles: sinTitulos(),
      leftTitles: ejeNumerico(titulo: tituloEjeY, espacio: 46),
      bottomTitles: ejeDeCategorias(etiquetas, titulo: tituloEjeX, cadaCuantas: _cadaCuantasEtiquetas),
    );

    if (curvaContinua) {
      return _campana(titulos);
    }
    return _barras(titulos);
  }

  Widget _barras(FlTitlesData titulos) {
    final grupos = <BarChartGroupData>[];
    for (var i = 0; i < alturas.length; i++) {
      grupos.add(BarChartGroupData(x: i, barRods: [
        BarChartRodData(
          toY: alturas[i],
          width: alturas.length > 30 ? 6 : 18,
          color: _colorDe(i),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
        ),
      ]));
    }

    return BarChart(BarChartData(
      maxY: techoDelEje(alturas),
      barGroups: grupos,
      gridData: cuadriculaSuave(),
      borderData: bordeDeEjes(),
      titlesData: titulos,
      alignment: BarChartAlignment.spaceAround,
    ));
  }

  Widget _campana(FlTitlesData titulos) {
    // La curva completa (línea) y, encima, solo el tramo resaltado con relleno.
    final curva = <FlSpot>[];
    final zona = <FlSpot>[];
    for (var i = 0; i < alturas.length; i++) {
      final punto = FlSpot(i.toDouble(), alturas[i]);
      curva.add(punto);
      if (resaltadas[i]) {
        zona.add(punto);
      }
    }

    return LineChart(LineChartData(
      minX: 0,
      maxX: alturas.length - 1,
      minY: 0,
      maxY: techoDelEje(alturas),
      gridData: cuadriculaSuave(),
      borderData: bordeDeEjes(),
      titlesData: titulos,
      lineTouchData: const LineTouchData(enabled: false),
      lineBarsData: [
        if (zona.isNotEmpty)
          LineChartBarData(
            spots: zona,
            color: Colors.transparent,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, color: ColoresUcal.primario.withValues(alpha: 0.45)),
          ),
        LineChartBarData(
          spots: curva,
          isCurved: true,
          color: ColoresUcal.lateral,
          barWidth: 2,
          dotData: const FlDotData(show: false),
        ),
      ],
    ));
  }

  Color _colorDe(int indice) {
    if (resaltadas[indice]) {
      return ColoresUcal.primario;
    }
    return ColoresUcal.primario.withValues(alpha: 0.2);
  }
}
