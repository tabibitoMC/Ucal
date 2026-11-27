// Estilo común de todas las gráficas: líneas de guía suaves y textos pequeños.

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';

const estiloEjes = TextStyle(fontSize: 11, color: ColoresUcal.textoSuave);

FlGridData cuadriculaSuave() {
  return FlGridData(
    drawVerticalLine: false,
    getDrawingHorizontalLine: (valor) => const FlLine(color: ColoresUcal.borde, strokeWidth: 1),
  );
}

FlBorderData sinBorde() {
  return FlBorderData(show: false);
}

/// Números del eje Y sin decimales innecesarios.
Widget textoEjeY(double valor, TitleMeta meta) {
  // El tope del eje (ej: 16.3) no es un número "redondo": no lo mostramos.
  if (valor == meta.max && valor != valor.roundToDouble()) {
    return const SizedBox.shrink();
  }
  return SideTitleWidget(
    meta: meta,
    child: Text(_numeroCorto(valor), style: estiloEjes),
  );
}

String _numeroCorto(double valor) {
  if (valor == valor.roundToDouble()) {
    return valor.toInt().toString();
  }
  return valor.toStringAsFixed(1);
}

AxisTitles sinTitulos() {
  return const AxisTitles(sideTitles: SideTitles(showTitles: false));
}

AxisTitles titulosEjeY() {
  return AxisTitles(
    sideTitles: SideTitles(showTitles: true, reservedSize: 40, getTitlesWidget: textoEjeY),
  );
}

/// Altura máxima del eje Y: el valor más alto + 15 %, para que la barra
/// más alta no toque el borde de arriba.
double techoDelEje(List<double> valores) {
  var mayor = 0.0;
  for (final valor in valores) {
    if (valor > mayor) {
      mayor = valor;
    }
  }
  if (mayor == 0) {
    return 1;
  }
  return mayor * 1.15;
}
