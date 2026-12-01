// Prueba de Levene: ¿los grupos tienen varianzas parecidas?
// La usan la prueba t y el ANOVA para revisar uno de sus supuestos.
//
// Idea: si las varianzas son iguales, las distancias de cada dato a la media
// de su grupo deberían ser parecidas en todos los grupos. Se hace un ANOVA
// sobre esas distancias. (Versión "basada en la media", igual que SPSS.)

import '../distribuciones/distribuciones.dart';
import 'calculos_basicos.dart';

class ResultadoLevene {
  final double f;
  final double glEntre;
  final double glDentro;
  final double pValor;

  ResultadoLevene(this.f, this.glEntre, this.glDentro, this.pValor);

  /// Si p > 0.05 no hay evidencia de varianzas distintas.
  bool get varianzasIguales => pValor > 0.05;
}

ResultadoLevene pruebaLevene(List<List<double>> grupos) {
  // Paso 1: distancia de cada dato a la media de su grupo.
  final distanciasPorGrupo = <List<double>>[];
  final todas = <double>[];

  for (final grupo in grupos) {
    final media = calcularMedia(grupo);
    final distancias = <double>[];
    for (final valor in grupo) {
      distancias.add((valor - media).abs());
    }
    distanciasPorGrupo.add(distancias);
    todas.addAll(distancias);
  }

  // Paso 2: ANOVA sobre las distancias.
  final mediaGeneral = calcularMedia(todas);
  var entreGrupos = 0.0;
  var dentroGrupos = 0.0;

  for (final distancias in distanciasPorGrupo) {
    final mediaGrupo = calcularMedia(distancias);
    final diferencia = mediaGrupo - mediaGeneral;
    entreGrupos += distancias.length * diferencia * diferencia;
    dentroGrupos += calcularSumaDeCuadrados(distancias);
  }

  final glEntre = (grupos.length - 1).toDouble();
  final glDentro = (todas.length - grupos.length).toDouble();

  // Si dentro de cada grupo todo es igual, no hay variación que comparar.
  if (dentroGrupos == 0) {
    return ResultadoLevene(0, glEntre, glDentro, 1);
  }

  final f = (entreGrupos / glEntre) / (dentroGrupos / glDentro);
  return ResultadoLevene(f, glEntre, glDentro, pValorF(f, glEntre, glDentro));
}
