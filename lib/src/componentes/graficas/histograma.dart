// Histograma con curva normal opcional (como en SPSS).
//
// Se dibuja con un LineChart (no con BarChart) para que el eje X sea numérico
// de verdad y la curva normal pueda ir encima, alineada con las barras.
// Cada barra es un rectángulo: una línea que sube, cruza y baja, rellena por debajo.

import 'package:backend/backend.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'estilo_graficas.dart';

class Histograma extends StatelessWidget {
  final List<double> valores;
  final bool mostrarCurvaNormal;
  final String tituloEjeX;

  const Histograma({
    super.key,
    required this.valores,
    this.mostrarCurvaNormal = false,
    this.tituloEjeX = '',
  });

  @override
  Widget build(BuildContext context) {
    final intervalos = calcularIntervalos(valores);
    if (intervalos.isEmpty) {
      return const SizedBox.shrink();
    }

    // Paso 1: una barra (rectángulo) por intervalo.
    final lineas = <LineChartBarData>[];
    final alturas = <double>[];
    for (final intervalo in intervalos) {
      lineas.add(_barra(intervalo));
      alturas.add(intervalo.cantidad.toDouble());
    }

    // Paso 2: la curva normal encima, si se pidió.
    var desde = intervalos.first.desde;
    var hasta = intervalos.last.hasta;

    if (mostrarCurvaNormal) {
      final curva = curvaNormalParaHistograma(valores);
      if (curva.isNotEmpty) {
        lineas.add(_curva(curva));
        desde = curva.first.x;
        hasta = curva.last.x;
        for (final punto in curva) {
          alturas.add(punto.y);
        }
      }
    }

    return LineChart(
      LineChartData(
        lineBarsData: lineas,
        minX: desde,
        maxX: hasta,
        minY: 0,
        maxY: techoDelEje(alturas),
        gridData: cuadriculaSuave(),
        borderData: bordeDeEjes(),
        lineTouchData: const LineTouchData(enabled: false),
        titlesData: FlTitlesData(
          topTitles: sinTitulos(),
          rightTitles: sinTitulos(),
          leftTitles: ejeNumerico(titulo: 'Frecuencia'),
          bottomTitles: ejeNumerico(titulo: tituloEjeX, espacio: 28),
        ),
      ),
    );
  }

  LineChartBarData _barra(IntervaloHistograma intervalo) {
    final altura = intervalo.cantidad.toDouble();

    return LineChartBarData(
      spots: [
        FlSpot(intervalo.desde, 0),
        FlSpot(intervalo.desde, altura),
        FlSpot(intervalo.hasta, altura),
        FlSpot(intervalo.hasta, 0),
      ],
      color: Colors.white, // borde blanco que separa las barras
      barWidth: 1.5,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(show: true, color: ColoresUcal.primario),
    );
  }

  LineChartBarData _curva(List<PuntoCurva> curva) {
    final puntos = <FlSpot>[];
    for (final punto in curva) {
      puntos.add(FlSpot(punto.x, punto.y));
    }

    return LineChartBarData(
      spots: puntos,
      isCurved: true,
      color: ColoresUcal.coral,
      barWidth: 2.5,
      dotData: const FlDotData(show: false),
    );
  }
}
