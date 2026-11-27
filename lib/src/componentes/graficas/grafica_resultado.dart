// Elige qué gráfica dibujar según lo que pidió el análisis.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';

import 'grafica_barras.dart';
import 'grafica_dispersion.dart';
import 'histograma.dart';

class GraficaResultado extends StatelessWidget {
  final DatosGrafica datos;
  final double alto;

  const GraficaResultado({super.key, required this.datos, this.alto = 260});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: alto,
      child: _elegirGrafica(),
    );
  }

  Widget _elegirGrafica() {
    switch (datos.tipo) {
      case TipoGrafica.histograma:
        return Histograma(valores: datos.valores);
      case TipoGrafica.barras:
      case TipoGrafica.barrasComparativas:
        return GraficaBarras(etiquetas: datos.etiquetas, alturas: datos.alturas);
      case TipoGrafica.dispersion:
        return GraficaDispersion(valoresX: datos.valoresX, valoresY: datos.valoresY);
      case TipoGrafica.ninguna:
        return const SizedBox.shrink();
    }
  }
}
