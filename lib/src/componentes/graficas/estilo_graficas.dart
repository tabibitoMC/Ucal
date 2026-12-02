// Estilo común de todas las gráficas: líneas de guía suaves, textos pequeños,
// títulos de los ejes y la paleta de colores de las series.

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';

const estiloEjes = TextStyle(fontSize: 11, color: ColoresUcal.textoSuave);
const estiloTituloEje = TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ColoresUcal.textoSuave);

/// Color de la serie número [indice]. Si hay más series que colores, se repiten.
Color colorDeSerie(int indice) {
  return ColoresUcal.serieGraficas[indice % ColoresUcal.serieGraficas.length];
}

FlGridData cuadriculaSuave() {
  return FlGridData(
    drawVerticalLine: false,
    getDrawingHorizontalLine: (valor) => const FlLine(color: ColoresUcal.borde, strokeWidth: 1),
  );
}

FlBorderData sinBorde() {
  return FlBorderData(show: false);
}

/// Borde solo abajo y a la izquierda, como los ejes de un gráfico clásico.
FlBorderData bordeDeEjes() {
  return FlBorderData(
    show: true,
    border: const Border(
      left: BorderSide(color: ColoresUcal.borde),
      bottom: BorderSide(color: ColoresUcal.borde),
    ),
  );
}

/// Números de un eje sin decimales innecesarios.
Widget textoDeNumero(double valor, TitleMeta meta) {
  // Los extremos del eje (ej: 16.3) suelen no ser "redondos": no los mostramos.
  final esExtremo = valor == meta.max || valor == meta.min;
  final pasos = valor / meta.appliedInterval;
  final noCaeEnUnPaso = (pasos - pasos.round()).abs() > 0.001;

  if (esExtremo && noCaeEnUnPaso) {
    return const SizedBox.shrink();
  }

  return SideTitleWidget(
    meta: meta,
    child: Text(numeroCorto(valor), style: estiloEjes),
  );
}

/// 5.0 -> "5", 12.25 -> "12.3", 0.25 -> "0.25"
String numeroCorto(double valor) {
  if (valor == valor.roundToDouble()) {
    return valor.toInt().toString();
  }
  if (valor.abs() < 1) {
    return valor.toStringAsFixed(2);
  }
  return valor.toStringAsFixed(1);
}

AxisTitles sinTitulos() {
  return const AxisTitles(sideTitles: SideTitles(showTitles: false));
}

/// Eje con números y, si se da, un título (ej: "Frecuencia").
AxisTitles ejeNumerico({String titulo = '', double espacio = 40}) {
  return AxisTitles(
    axisNameWidget: titulo.isEmpty ? null : Text(titulo, style: estiloTituloEje),
    axisNameSize: titulo.isEmpty ? 0 : 20,
    sideTitles: SideTitles(showTitles: true, reservedSize: espacio, getTitlesWidget: textoDeNumero),
  );
}

/// Eje con una etiqueta de texto por posición (categorías).
/// Con [cadaCuantas] = 5 solo se escribe una de cada 5 (para ejes con muchos valores).
AxisTitles ejeDeCategorias(List<String> etiquetas, {String titulo = '', int cadaCuantas = 1}) {
  return AxisTitles(
    axisNameWidget: titulo.isEmpty ? null : Text(titulo, style: estiloTituloEje),
    axisNameSize: titulo.isEmpty ? 0 : 20,
    sideTitles: SideTitles(
      showTitles: true,
      reservedSize: 30,
      interval: 1,
      getTitlesWidget: (valor, meta) {
        final indice = valor.toInt();
        final esEntero = valor == indice.toDouble();
        final fueraDeRango = indice < 0 || indice >= etiquetas.length;
        if (!esEntero || fueraDeRango || indice % cadaCuantas != 0) {
          return const SizedBox.shrink();
        }
        return SideTitleWidget(
          meta: meta,
          child: Text(recortarEtiqueta(etiquetas[indice]), style: estiloEjes),
        );
      },
    ),
  );
}

/// Etiquetas largas se recortan para que no se encimen.
String recortarEtiqueta(String texto) {
  if (texto.length <= 12) {
    return texto;
  }
  return '${texto.substring(0, 11)}…';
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
