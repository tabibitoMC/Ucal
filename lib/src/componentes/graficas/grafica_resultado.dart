// Elige qué gráfica dibujar según el tipo que mandó el backend.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';

import 'diagrama_caja.dart';
import 'grafica_barras.dart';
import 'grafica_barras_agrupadas.dart';
import 'grafica_circular.dart';
import 'grafica_dispersion.dart';
import 'grafica_distribucion.dart';
import 'grafica_lineas.dart';
import 'histograma.dart';

class GraficaResultado extends StatelessWidget {
  final DatosGrafica datos;
  final double alto;

  const GraficaResultado({super.key, required this.datos, this.alto = 300});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: alto,
      child: _elegirGrafica(),
    );
  }

  Widget _elegirGrafica() {
    switch (datos.tipo) {
      case TipoGrafica.barras:
      case TipoGrafica.barrasComparativas:
        return GraficaBarras(
          etiquetas: datos.etiquetas,
          alturas: datos.alturas,
          juntas: datos.barrasJuntas,
          tituloEjeX: datos.tituloEjeX,
          tituloEjeY: datos.tituloEjeY,
        );

      case TipoGrafica.barrasAgrupadas:
        return GraficaBarrasAgrupadas(
          etiquetas: datos.etiquetas,
          series: datos.series,
          tituloEjeX: datos.tituloEjeX,
          tituloEjeY: datos.tituloEjeY,
        );

      case TipoGrafica.circular:
        return GraficaCircular(etiquetas: datos.etiquetas, valores: datos.alturas);

      case TipoGrafica.anillo:
        return GraficaCircular(etiquetas: datos.etiquetas, valores: datos.alturas, esAnillo: true);

      case TipoGrafica.lineas:
        return GraficaLineas(
          etiquetas: datos.etiquetas,
          valores: datos.alturas,
          tituloEjeX: datos.tituloEjeX,
          tituloEjeY: datos.tituloEjeY,
        );

      case TipoGrafica.histograma:
        return Histograma(
          valores: datos.valores,
          mostrarCurvaNormal: datos.mostrarCurvaNormal,
          tituloEjeX: datos.tituloEjeX,
        );

      case TipoGrafica.caja:
        return DiagramaCaja(cajas: datos.cajas, tituloEjeY: datos.tituloEjeY);

      // Dispersión, Q-Q y P-P se dibujan igual: puntos + una recta.
      case TipoGrafica.dispersion:
      case TipoGrafica.qqNormal:
      case TipoGrafica.ppNormal:
        return GraficaDispersion(
          valoresX: datos.valoresX,
          valoresY: datos.valoresY,
          grupos: datos.gruposDePuntos,
          recta: datos.recta,
          tituloEjeX: datos.tituloEjeX,
          tituloEjeY: datos.tituloEjeY,
        );

      case TipoGrafica.distribucion:
        return GraficaDistribucion(
          etiquetas: datos.etiquetas,
          alturas: datos.alturas,
          resaltadas: datos.resaltadas,
          curvaContinua: datos.curvaContinua,
          tituloEjeX: datos.tituloEjeX,
          tituloEjeY: datos.tituloEjeY,
        );
      case TipoGrafica.ninguna:
        return const SizedBox.shrink();
    }
  }
}
