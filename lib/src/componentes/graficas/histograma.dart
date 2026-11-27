// Histograma: barras pegadas que muestran cómo se reparten los valores.

import 'package:backend/backend.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'estilo_graficas.dart';

class Histograma extends StatelessWidget {
  final List<double> valores;

  const Histograma({super.key, required this.valores});

  @override
  Widget build(BuildContext context) {
    final intervalos = calcularIntervalos(valores);

    final grupos = <BarChartGroupData>[];
    for (var i = 0; i < intervalos.length; i++) {
      grupos.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: intervalos[i].cantidad.toDouble(),
              color: ColoresUcal.primario,
              width: 28,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        barGroups: grupos,
        groupsSpace: 2,
        maxY: techoDelEje([for (final intervalo in intervalos) intervalo.cantidad.toDouble()]),
        gridData: cuadriculaSuave(),
        borderData: sinBorde(),
        titlesData: FlTitlesData(
          topTitles: sinTitulos(),
          rightTitles: sinTitulos(),
          leftTitles: titulosEjeY(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (valor, meta) {
                final intervalo = intervalos[valor.toInt()];
                return SideTitleWidget(
                  meta: meta,
                  child: Text(intervalo.desde.toStringAsFixed(1), style: estiloEjes),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (grupo, indiceGrupo, barra, indiceBarra) {
              final intervalo = intervalos[grupo.x];
              return BarTooltipItem(
                '${intervalo.desde.toStringAsFixed(1)} – ${intervalo.hasta.toStringAsFixed(1)}\n'
                '${intervalo.cantidad} casos',
                const TextStyle(color: Colors.white, fontSize: 12),
              );
            },
          ),
        ),
      ),
    );
  }
}
