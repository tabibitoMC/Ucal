// Gráfico circular (pastel) y de anillo. Cada porción muestra su porcentaje
// y al lado va la leyenda con los nombres.

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'estilo_graficas.dart';
import 'leyenda.dart';

class GraficaCircular extends StatelessWidget {
  final List<String> etiquetas;
  final List<double> valores;

  /// true = anillo (con hueco en el centro).
  final bool esAnillo;

  const GraficaCircular({
    super.key,
    required this.etiquetas,
    required this.valores,
    this.esAnillo = false,
  });

  @override
  Widget build(BuildContext context) {
    var total = 0.0;
    for (final valor in valores) {
      total += valor;
    }

    // Paso 1: una porción por categoría, con su porcentaje.
    final porciones = <PieChartSectionData>[];
    final porcentajes = <String>[];

    for (var i = 0; i < valores.length; i++) {
      final porcentaje = valores[i] / total * 100;
      porcentajes.add('${porcentaje.toStringAsFixed(1)} %');

      porciones.add(
        PieChartSectionData(
          value: valores[i],
          color: colorDeSerie(i),
          radius: esAnillo ? 46 : 100,
          // Las porciones muy pequeñas no llevan texto para que no se encime.
          title: porcentaje >= 5 ? '${porcentaje.toStringAsFixed(0)}%' : '',
          titleStyle: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    final pastel = PieChart(
      PieChartData(
        sections: porciones,
        centerSpaceRadius: esAnillo ? 60 : 0,
        sectionsSpace: 2,
        startDegreeOffset: -90, // empezar arriba, como un reloj
      ),
    );

    final leyenda = Leyenda(nombres: etiquetas, detalles: porcentajes, vertical: true);

    // Paso 2: en pantallas anchas la leyenda va al lado; en celular, abajo.
    return LayoutBuilder(
      builder: (context, limites) {
        if (limites.maxWidth > 480) {
          return Row(
            children: [
              Expanded(child: pastel),
              const SizedBox(width: 24),
              SingleChildScrollView(child: leyenda),
              const SizedBox(width: 24),
            ],
          );
        }
        return Column(
          children: [
            Expanded(child: pastel),
            const SizedBox(height: 12),
            Leyenda(nombres: etiquetas, detalles: porcentajes),
          ],
        );
      },
    );
  }
}
