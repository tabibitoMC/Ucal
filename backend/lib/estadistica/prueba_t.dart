// Prueba t para muestras independientes.
// Pregunta que responde: ¿la media de una variable es distinta entre dos grupos?
// Ejemplo: ¿la nota final es distinta entre hombres y mujeres?
//
// Igual que SPSS, calcula dos versiones:
//   - Varianzas iguales (t de Student clásica)
//   - Varianzas distintas (t de Welch)
// y usa la prueba de Levene para decidir cuál leer.

import 'dart:math';

import '../distribuciones/distribuciones.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'calculos_basicos.dart';
import 'formato.dart';

/// Los datos de un grupo ya separados.
class _Grupo {
  final String nombre;
  final List<double> valores;

  _Grupo(this.nombre, this.valores);

  int get n => valores.length;
  double get media => calcularMedia(valores);
  double get varianza => calcularVarianza(valores);
  double get desviacion => calcularDesviacion(valores);
  double get errorEstandar => calcularErrorEstandar(valores);
}

Resultado pruebaTIndependiente(Dataset datos, int columnaPrueba, int columnaGrupo) {
  final variable = datos.variables[columnaPrueba];
  final variableGrupo = datos.variables[columnaGrupo];
  final titulo = 'Prueba t: ${variable.nombreVisible} según ${variableGrupo.nombreVisible}';

  // Paso 1: separar los valores en los dos grupos.
  final grupos = _separarEnGrupos(datos, columnaPrueba, columnaGrupo);

  if (grupos.length != 2) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: [
        'La variable de agrupación debe tener exactamente 2 grupos '
            '(tiene ${grupos.length}). Para 3 o más grupos usa ANOVA.',
      ],
    );
  }

  final a = grupos[0];
  final b = grupos[1];

  if (a.n < 2 || b.n < 2) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['Cada grupo necesita al menos 2 valores numéricos.'],
    );
  }

  // Paso 2: prueba de Levene (¿las varianzas son parecidas?).
  final levene = _pruebaLevene(a.valores, b.valores);

  // Paso 3: t con varianzas iguales.
  final glIguales = (a.n + b.n - 2).toDouble();
  final varianzaCombinada =
      ((a.n - 1) * a.varianza + (b.n - 1) * b.varianza) / glIguales;
  final errorIguales = sqrt(varianzaCombinada * (1 / a.n + 1 / b.n));
  final diferencia = a.media - b.media;
  final tIguales = diferencia / errorIguales;
  final pIguales = pValorT(tIguales, glIguales);

  // Paso 4: t de Welch (varianzas distintas).
  final parteA = a.varianza / a.n;
  final parteB = b.varianza / b.n;
  final errorWelch = sqrt(parteA + parteB);
  final tWelch = diferencia / errorWelch;
  final glWelch = (parteA + parteB) * (parteA + parteB) /
      (parteA * parteA / (a.n - 1) + parteB * parteB / (b.n - 1));
  final pWelch = pValorT(tWelch, glWelch);

  // Paso 5: intervalos de confianza al 95 % de la diferencia.
  final margenIguales = valorCriticoT(glIguales) * errorIguales;
  final margenWelch = valorCriticoT(glWelch) * errorWelch;

  // Paso 6: tablas.
  final tablaGrupos = TablaResultado(
    titulo: 'Estadísticas de grupo',
    encabezados: [variableGrupo.nombreVisible, 'N', 'Media', 'Desv. estándar', 'Error estándar'],
    filas: [
      for (final grupo in grupos)
        [
          variableGrupo.textoDeValor(grupo.nombre),
          '${grupo.n}',
          formatear(grupo.media),
          formatear(grupo.desviacion),
          formatear(grupo.errorEstandar),
        ],
    ],
  );

  final tablaPrueba = TablaResultado(
    titulo: 'Prueba de muestras independientes',
    encabezados: [
      '',
      'Levene F',
      'Levene p',
      't',
      'gl',
      'p (bilateral)',
      'Dif. de medias',
      'IC 95 % inferior',
      'IC 95 % superior',
    ],
    filas: [
      [
        'Se asumen varianzas iguales',
        formatear(levene.f),
        formatearPValor(levene.pValor),
        formatear(tIguales),
        formatearValor(glIguales),
        formatearPValor(pIguales),
        formatear(diferencia),
        formatear(diferencia - margenIguales),
        formatear(diferencia + margenIguales),
      ],
      [
        'No se asumen varianzas iguales',
        '',
        '',
        formatear(tWelch),
        formatear(glWelch),
        formatearPValor(pWelch),
        formatear(diferencia),
        formatear(diferencia - margenWelch),
        formatear(diferencia + margenWelch),
      ],
    ],
    nota: 'Si Levene p > 0.05, lee la fila de varianzas iguales; si no, la de abajo.',
  );

  // Paso 7: elegir qué fila interpretar según Levene.
  final varianzasIguales = levene.pValor > 0.05;
  final pElegido = varianzasIguales ? pIguales : pWelch;
  final tElegido = varianzasIguales ? tIguales : tWelch;

  final pasos = [
    PasoSolucion(
      titulo: 'Diferencia de medias',
      formula: 'd = x̄1 - x̄2',
      sustitucion: 'd = ${formatear(a.media)} - ${formatear(b.media)}',
      valor: formatear(diferencia),
    ),
    PasoSolucion(
      titulo: 'Varianza combinada',
      formula: 'sp² = [(n1-1)·s1² + (n2-1)·s2²] / (n1+n2-2)',
      sustitucion:
          'sp² = [${a.n - 1}·${formatear(a.varianza)} + ${b.n - 1}·${formatear(b.varianza)}] / ${glIguales.toInt()}',
      valor: formatear(varianzaCombinada),
      explicacion: 'Une la dispersión de los dos grupos en un solo valor.',
    ),
    PasoSolucion(
      titulo: 'Error estándar de la diferencia',
      formula: 'EE = √[sp² · (1/n1 + 1/n2)]',
      sustitucion: 'EE = √[${formatear(varianzaCombinada)} · (1/${a.n} + 1/${b.n})]',
      valor: formatear(errorIguales),
    ),
    PasoSolucion(
      titulo: 'Estadístico t',
      formula: 't = d / EE',
      sustitucion: 't = ${formatear(diferencia)} / ${formatear(errorIguales)}',
      valor: formatear(tIguales),
    ),
    PasoSolucion(
      titulo: 'p-valor',
      formula: 'p = P(|T| ≥ |t|) con gl = n1 + n2 - 2',
      sustitucion: 'gl = ${glIguales.toInt()}',
      valor: formatearPValor(pIguales),
      explicacion: 'Probabilidad de ver una diferencia así de grande si en realidad no hubiera diferencia.',
    ),
  ];

  final advertencias = <String>[];
  if (!varianzasIguales) {
    advertencias.add(
      'Levene es significativo (p ${formatearPValorConSigno(levene.pValor)}): '
      'las varianzas son distintas, por eso se interpreta la t de Welch.',
    );
  }
  if (a.n < 15 || b.n < 15) {
    advertencias.add(
      'Algún grupo tiene menos de 15 casos. Revisa que los datos sean aproximadamente '
      'normales, o considera la prueba U de Mann-Whitney.',
    );
  }

  final interpretacion =
      'La diferencia de ${variable.nombreVisible} entre '
      '"${variableGrupo.textoDeValor(a.nombre)}" (media ${formatear(a.media, decimales: 2)}) y '
      '"${variableGrupo.textoDeValor(b.nombre)}" (media ${formatear(b.media, decimales: 2)}) '
      '${describirSignificancia(pElegido)}, t = ${formatear(tElegido, decimales: 2)}.';

  return Resultado(
    titulo: titulo,
    tablas: [tablaGrupos, tablaPrueba],
    pasos: pasos,
    advertencias: advertencias,
    interpretacion: interpretacion,
    grafica: DatosGrafica(
      tipo: TipoGrafica.barrasComparativas,
      titulo: 'Media de ${variable.nombreVisible} por grupo',
      etiquetas: [
        variableGrupo.textoDeValor(a.nombre),
        variableGrupo.textoDeValor(b.nombre),
      ],
      alturas: [a.media, b.media],
    ),
  );
}

/// Recorre las filas y reparte cada valor numérico en su grupo.
List<_Grupo> _separarEnGrupos(Dataset datos, int columnaPrueba, int columnaGrupo) {
  final valoresPorGrupo = <String, List<double>>{};

  for (final fila in datos.filas) {
    final grupo = fila[columnaGrupo];
    final valor = convertirANumero(fila[columnaPrueba]);

    if (grupo.isEmpty || valor == null) {
      continue;
    }

    valoresPorGrupo.putIfAbsent(grupo, () => []);
    valoresPorGrupo[grupo]!.add(valor);
  }

  final grupos = <_Grupo>[];
  valoresPorGrupo.forEach((nombre, valores) {
    grupos.add(_Grupo(nombre, valores));
  });
  return grupos;
}

/// Resultado de la prueba de Levene.
class _Levene {
  final double f;
  final double pValor;

  _Levene(this.f, this.pValor);
}

/// Prueba de Levene (basada en la media, igual que SPSS).
/// Idea: si las varianzas son iguales, las distancias de cada dato a la media
/// de su grupo deberían ser parecidas en ambos grupos. Se hace un ANOVA
/// sobre esas distancias.
_Levene _pruebaLevene(List<double> grupoA, List<double> grupoB) {
  final distanciasA = _distanciasALaMedia(grupoA);
  final distanciasB = _distanciasALaMedia(grupoB);
  final todas = [...distanciasA, ...distanciasB];

  final mediaGeneral = calcularMedia(todas);
  final mediaA = calcularMedia(distanciasA);
  final mediaB = calcularMedia(distanciasB);

  // Variación ENTRE grupos.
  final entreGrupos = distanciasA.length * pow(mediaA - mediaGeneral, 2) +
      distanciasB.length * pow(mediaB - mediaGeneral, 2);

  // Variación DENTRO de los grupos.
  final dentroGrupos =
      calcularSumaDeCuadrados(distanciasA) + calcularSumaDeCuadrados(distanciasB);

  final glEntre = 1.0;
  final glDentro = (todas.length - 2).toDouble();

  if (dentroGrupos == 0) {
    return _Levene(0, 1);
  }

  final f = (entreGrupos / glEntre) / (dentroGrupos / glDentro);
  return _Levene(f, pValorF(f, glEntre, glDentro));
}

List<double> _distanciasALaMedia(List<double> valores) {
  final media = calcularMedia(valores);
  final distancias = <double>[];

  for (final valor in valores) {
    distancias.add((valor - media).abs());
  }
  return distancias;
}
