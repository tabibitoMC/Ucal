// Diagrama de dispersión: un punto por caso.
// También sirve para los gráficos Q-Q y P-P (puntos + línea diagonal).
//
// - Si hay grupos, cada grupo es una serie de otro color (con leyenda).
// - Si hay una recta (regresión o referencia), se dibuja encima.

import 'dart:math';

import 'package:backend/backend.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'estilo_graficas.dart';
import 'leyenda.dart';

class GraficaDispersion extends StatelessWidget {
  final List<double> valoresX;
  final List<double> valoresY;
  final List<String> grupos;
  final Recta? recta;
  final String tituloEjeX;
  final String tituloEjeY;

  const GraficaDispersion({
    super.key,
    required this.valoresX,
    required this.valoresY,
    this.grupos = const [],
    this.recta,
    this.tituloEjeX = '',
    this.tituloEjeY = '',
  });

  @override
  Widget build(BuildContext context) {
    final hayGrupos = grupos.isNotEmpty;

    // Paso 1: separar los puntos por grupo (o todos en uno solo).
    final puntosPorGrupo = <String, List<FlSpot>>{};
    for (var i = 0; i < valoresX.length; i++) {
      final grupo = hayGrupos ? grupos[i] : '';
      puntosPorGrupo.putIfAbsent(grupo, () => []);
      puntosPorGrupo[grupo]!.add(FlSpot(valoresX[i], valoresY[i]));
    }

    // Paso 2: una serie de puntos (sin línea) por grupo.
    final series = <LineChartBarData>[];
    var indiceColor = 0;
    for (final puntos in puntosPorGrupo.values) {
      final color = hayGrupos ? colorDeSerie(indiceColor) : ColoresUcal.primario;
      series.add(_serieDePuntos(puntos, color));
      indiceColor++;
    }

    // Paso 3: los límites de los ejes, con un poco de margen.
    final limites = _Limites.calcular(valoresX, valoresY);

    // Paso 4: la recta de un extremo al otro del eje X.
    if (recta != null) {
      series.add(_lineaRecta(recta!, limites.minX, limites.maxX));
    }

    final grafica = LineChart(
      LineChartData(
        lineBarsData: series,
        minX: limites.minX,
        maxX: limites.maxX,
        minY: limites.minY,
        maxY: limites.maxY,
        gridData: cuadriculaSuave(),
        borderData: bordeDeEjes(),
        lineTouchData: const LineTouchData(enabled: false),
        clipData: const FlClipData.all(), // la recta no se sale del área
        titlesData: FlTitlesData(
          topTitles: sinTitulos(),
          rightTitles: sinTitulos(),
          leftTitles: ejeNumerico(titulo: tituloEjeY),
          bottomTitles: ejeNumerico(titulo: tituloEjeX, espacio: 28),
        ),
      ),
    );

    if (!hayGrupos) {
      return grafica;
    }

    return Column(
      children: [
        Leyenda(nombres: puntosPorGrupo.keys.toList()),
        const SizedBox(height: 12),
        Expanded(child: grafica),
      ],
    );
  }

  /// Solo puntos: la línea que los uniría es transparente.
  LineChartBarData _serieDePuntos(List<FlSpot> puntos, Color color) {
    return LineChartBarData(
      spots: puntos,
      color: Colors.transparent,
      barWidth: 0,
      dotData: FlDotData(
        getDotPainter: (punto, porcentaje, linea, indice) => FlDotCirclePainter(
          radius: 4.5,
          color: color.withValues(alpha: 0.75),
          strokeWidth: 0,
        ),
      ),
    );
  }

  LineChartBarData _lineaRecta(Recta recta, double desde, double hasta) {
    return LineChartBarData(
      spots: [
        FlSpot(desde, recta.evaluar(desde)),
        FlSpot(hasta, recta.evaluar(hasta)),
      ],
      color: ColoresUcal.coral,
      barWidth: 2,
      dotData: const FlDotData(show: false),
    );
  }
}

/// Mínimos y máximos de los ejes, con 5 % de margen para que ningún
/// punto quede pegado al borde.
class _Limites {
  final double minX;
  final double maxX;
  final double minY;
  final double maxY;

  _Limites(this.minX, this.maxX, this.minY, this.maxY);

  static _Limites calcular(List<double> valoresX, List<double> valoresY) {
    var minX = valoresX.first;
    var maxX = valoresX.first;
    var minY = valoresY.first;
    var maxY = valoresY.first;

    for (var i = 0; i < valoresX.length; i++) {
      minX = min(minX, valoresX[i]);
      maxX = max(maxX, valoresX[i]);
      minY = min(minY, valoresY[i]);
      maxY = max(maxY, valoresY[i]);
    }

    final margenX = _margen(minX, maxX);
    final margenY = _margen(minY, maxY);
    return _Limites(minX - margenX, maxX + margenX, minY - margenY, maxY + margenY);
  }

  static double _margen(double minimo, double maximo) {
    final rango = maximo - minimo;
    if (rango == 0) {
      return 1;
    }
    return rango * 0.05;
  }
}
