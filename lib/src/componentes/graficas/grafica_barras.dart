// Gráfica de barras: una barra por categoría (frecuencias o medias por grupo).

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import 'estilo_graficas.dart';

class GraficaBarras extends StatelessWidget {
  final List<String> etiquetas;
  final List<double> alturas;
  final String tituloEjeX;
  final String tituloEjeY;

  /// Barras pegadas y de un solo color, como un histograma de intervalos.
  final bool juntas;

  const GraficaBarras({
    super.key,
    required this.etiquetas,
    required this.alturas,
    this.tituloEjeX = '',
    this.tituloEjeY = '',
    this.juntas = false,
  });

  @override
  Widget build(BuildContext context) {
    // Para barras juntas, el ancho de cada barra depende del espacio disponible.
    return LayoutBuilder(
      builder: (context, espacio) {
        const margenDelEjeY = 60.0;
        final anchoJuntas = (espacio.maxWidth - margenDelEjeY) / alturas.length;
        return _grafica(juntas ? anchoJuntas : 26);
      },
    );
  }

  Widget _grafica(double anchoBarra) {
    final grupos = <BarChartGroupData>[];

    for (var i = 0; i < alturas.length; i++) {
      grupos.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: alturas[i],
              // Separadas: cada barra con su color, para distinguirlas.
              // Juntas: un solo color, porque son partes de la misma variable.
              color: juntas ? colorDeSerie(0) : colorDeSerie(i),
              width: anchoBarra,
              borderRadius: juntas ? BorderRadius.zero : const BorderRadius.vertical(top: Radius.circular(6)),
              borderSide: juntas ? const BorderSide(color: Colors.white, width: 1) : BorderSide.none,
            ),
          ],
        ),
      );
    }

    return BarChart(
      BarChartData(
        barGroups: grupos,
        maxY: techoDelEje(alturas),
        alignment: juntas ? BarChartAlignment.center : BarChartAlignment.spaceAround,
        groupsSpace: 0,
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
