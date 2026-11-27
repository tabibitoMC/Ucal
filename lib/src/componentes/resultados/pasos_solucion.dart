// La "solución paso a paso": fórmula, sustitución y resultado de cada paso.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';

class PasosSolucion extends StatelessWidget {
  final List<PasoSolucion> pasos;

  const PasosSolucion({super.key, required this.pasos});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < pasos.length; i++) _Paso(numero: i + 1, paso: pasos[i]),
      ],
    );
  }
}

class _Paso extends StatelessWidget {
  final int numero;
  final PasoSolucion paso;

  const _Paso({required this.numero, required this.paso});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Número del paso en un círculo.
          CircleAvatar(
            radius: 13,
            backgroundColor: ColoresUcal.primarioSuave,
            child: Text(
              '$numero',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ColoresUcal.primarioOscuro,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(paso.titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                _LineaFormula(paso.formula, destacada: false),
                _LineaFormula('${paso.sustitucion} = ${paso.valor}', destacada: true),
                if (paso.explicacion.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      paso.explicacion,
                      style: const TextStyle(fontSize: 12.5, color: ColoresUcal.textoSuave),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LineaFormula extends StatelessWidget {
  final String texto;
  final bool destacada;

  const _LineaFormula(this.texto, {required this.destacada});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: destacada ? ColoresUcal.primarioSuave : ColoresUcal.fondo,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontSize: 13.5,
          // Números del mismo ancho para que las fórmulas se alineen.
          fontFeatures: const [FontFeature.tabularFigures()],
          fontWeight: destacada ? FontWeight.w600 : FontWeight.w400,
          color: destacada ? ColoresUcal.primarioOscuro : ColoresUcal.texto,
        ),
      ),
    );
  }
}
