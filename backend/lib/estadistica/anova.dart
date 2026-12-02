// ANOVA de un factor.
// Pregunta que responde: ¿la media de una variable es distinta entre 3 o más grupos?
// Ejemplo: ¿la nota es distinta entre las carreras de Sistemas, Industrial y Civil?
//
// Idea: compara cuánto varían las medias ENTRE grupos con cuánto varían los
// datos DENTRO de cada grupo. Si la variación entre grupos es mucho mayor,
// las medias son distintas (F grande, p pequeño).
//
// Si sale significativo, la prueba post hoc de Bonferroni dice QUÉ pares de
// grupos son distintos.

import 'dart:math';

import '../distribuciones/distribuciones.dart';
import '../graficas/agrupar.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'calculos_basicos.dart';
import 'formato.dart';
import 'levene.dart';

Resultado anovaUnFactor(Dataset datos, int columnaValor, int columnaGrupo) {
  final variable = datos.variables[columnaValor];
  final variableGrupo = datos.variables[columnaGrupo];
  final titulo = 'ANOVA: ${variable.nombreVisible} según ${variableGrupo.nombreVisible}';

  // Paso 1: separar los valores por grupo.
  final porGrupo = valoresPorGrupo(datos, columnaValor, columnaGrupo);
  final nombres = categoriasOrdenadas(porGrupo.keys);

  if (nombres.length < 2) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['La variable de agrupación necesita al menos 2 grupos (tiene ${nombres.length}).'],
    );
  }

  final grupos = <List<double>>[];
  for (final nombre in nombres) {
    if (porGrupo[nombre]!.length < 2) {
      return Resultado(
        titulo: titulo,
        tablas: [],
        advertencias: [
          'El grupo "${variableGrupo.textoDeValor(nombre)}" tiene menos de 2 datos. '
              'Cada grupo necesita al menos 2.',
        ],
      );
    }
    grupos.add(porGrupo[nombre]!);
  }

  // Paso 2: media general y de cada grupo.
  final todos = <double>[];
  for (final grupo in grupos) {
    todos.addAll(grupo);
  }
  final n = todos.length;
  final k = grupos.length;
  final mediaGeneral = calcularMedia(todos);

  // Paso 3: sumas de cuadrados.
  // Entre grupos: cuánto se alejan las medias de los grupos de la media general.
  var sumaEntre = 0.0;
  for (final grupo in grupos) {
    final diferencia = calcularMedia(grupo) - mediaGeneral;
    sumaEntre += grupo.length * diferencia * diferencia;
  }
  // Dentro de grupos: cuánto se alejan los datos de la media de su propio grupo.
  var sumaDentro = 0.0;
  for (final grupo in grupos) {
    sumaDentro += calcularSumaDeCuadrados(grupo);
  }
  final sumaTotal = sumaEntre + sumaDentro;

  // Si dentro de cada grupo todos los valores son iguales, F sería una
  // división entre 0: no hay variación con la cual comparar.
  if (sumaDentro == 0) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: [
        'Dentro de cada grupo todos los valores son iguales, así que no hay variación '
            'para comparar y la prueba no se puede calcular. Revisa que la variable sea la correcta.',
      ],
    );
  }

  // Paso 4: grados de libertad, medias cuadráticas y F.
  final glEntre = (k - 1).toDouble();
  final glDentro = (n - k).toDouble();
  final mediaCuadraticaEntre = sumaEntre / glEntre;
  final mediaCuadraticaDentro = sumaDentro / glDentro;
  final f = mediaCuadraticaEntre / mediaCuadraticaDentro;
  final pValor = pValorF(f, glEntre, glDentro);
  final etaCuadrado = sumaEntre / sumaTotal;

  // Paso 5: supuesto de varianzas iguales.
  final levene = pruebaLevene(grupos);

  // Paso 6: tablas.
  final tablaDescriptiva = TablaResultado(
    titulo: 'Descriptivos por grupo',
    encabezados: [variableGrupo.nombreVisible, 'N', 'Media', 'Desv. estándar'],
    filas: [
      for (var i = 0; i < k; i++)
        [
          variableGrupo.textoDeValor(nombres[i]),
          '${grupos[i].length}',
          formatear(calcularMedia(grupos[i])),
          formatear(calcularDesviacion(grupos[i])),
        ],
      ['Total', '$n', formatear(mediaGeneral), formatear(calcularDesviacion(todos))],
    ],
  );

  final tablaAnova = TablaResultado(
    titulo: 'ANOVA',
    encabezados: ['Fuente', 'Suma de cuadrados', 'gl', 'Media cuadrática', 'F', 'p'],
    filas: [
      [
        'Entre grupos',
        formatear(sumaEntre),
        formatearValor(glEntre),
        formatear(mediaCuadraticaEntre),
        formatear(f),
        formatearPValor(pValor),
      ],
      ['Dentro de grupos', formatear(sumaDentro), formatearValor(glDentro), formatear(mediaCuadraticaDentro), '', ''],
      ['Total', formatear(sumaTotal), '${n - 1}', '', '', ''],
    ],
    nota: 'Tamaño del efecto: η² = ${formatear(etaCuadrado)} '
        '(${_describirEta(etaCuadrado)}). '
        'Levene: F = ${formatear(levene.f)}, p ${formatearPValorConSigno(levene.pValor)}.',
  );

  final tablaPostHoc = _comparacionesBonferroni(grupos, nombres, variableGrupo.textoDeValor, mediaCuadraticaDentro, glDentro);

  // Paso 7: solución paso a paso.
  final pasos = [
    PasoSolucion(
      titulo: 'Suma de cuadrados entre grupos',
      formula: 'SCE = Σ n · (media del grupo - x̄)²',
      sustitucion: 'x̄ (media general) = ${formatear(mediaGeneral)}',
      valor: formatear(sumaEntre),
      explicacion: 'Cuánto se separan las medias de los grupos de la media general.',
    ),
    PasoSolucion(
      titulo: 'Suma de cuadrados dentro de grupos',
      formula: 'SCD = Σ (x - media de su grupo)²',
      sustitucion: 'suma de la variación dentro de cada uno de los $k grupos',
      valor: formatear(sumaDentro),
      explicacion: 'Cuánto varían los datos dentro de su propio grupo.',
    ),
    PasoSolucion(
      titulo: 'Medias cuadráticas',
      formula: 'MCE = SCE / (k - 1)   ·   MCD = SCD / (N - k)',
      sustitucion: 'MCE = ${formatear(sumaEntre)} / ${k - 1}   ·   MCD = ${formatear(sumaDentro)} / ${n - k}',
      valor: '${formatear(mediaCuadraticaEntre)}  ·  ${formatear(mediaCuadraticaDentro)}',
    ),
    PasoSolucion(
      titulo: 'Estadístico F',
      formula: 'F = MCE / MCD',
      sustitucion: 'F = ${formatear(mediaCuadraticaEntre)} / ${formatear(mediaCuadraticaDentro)}',
      valor: formatear(f),
      explicacion: 'Si F es mucho mayor que 1, las medias de los grupos son distintas.',
    ),
    PasoSolucion(
      titulo: 'p-valor',
      formula: 'p = P(F(gl1, gl2) ≥ F)',
      sustitucion: 'gl1 = ${k - 1}, gl2 = ${n - k}',
      valor: formatearPValor(pValor),
    ),
  ];

  // Paso 8: advertencias e interpretación.
  final advertencias = <String>[];
  if (!levene.varianzasIguales) {
    advertencias.add(
      'Levene es significativo (p ${formatearPValorConSigno(levene.pValor)}): las varianzas de los '
      'grupos son distintas. El ANOVA es menos confiable; considera Kruskal-Wallis o Welch.',
    );
  }
  if (k == 2) {
    advertencias.add('Con solo 2 grupos, el ANOVA equivale a la prueba t (F = t²).');
  }

  var interpretacion = 'La diferencia de medias de ${variable.nombreVisible} entre los $k grupos '
      '${describirSignificancia(pValor)}, F(${k - 1}, ${n - k}) = ${formatear(f, decimales: 2)}. ';
  if (pValor < 0.05) {
    interpretacion += 'Mira la tabla de Bonferroni para ver qué pares de grupos son distintos.';
  } else {
    interpretacion += 'No hay evidencia de que las medias de los grupos sean distintas.';
  }

  final etiquetas = <String>[];
  final medias = <double>[];
  for (var i = 0; i < k; i++) {
    etiquetas.add(variableGrupo.textoDeValor(nombres[i]));
    medias.add(calcularMedia(grupos[i]));
  }

  return Resultado(
    titulo: titulo,
    tablas: [tablaDescriptiva, tablaAnova, tablaPostHoc],
    pasos: pasos,
    advertencias: advertencias,
    interpretacion: interpretacion,
    grafica: DatosGrafica(
      tipo: TipoGrafica.barrasComparativas,
      titulo: 'Media de ${variable.nombreVisible} por grupo',
      tituloEjeX: variableGrupo.nombreVisible,
      tituloEjeY: 'Media',
      etiquetas: etiquetas,
      alturas: medias,
    ),
  );
}

/// Compara cada par de grupos con una t que usa la varianza de todos (MCD),
/// y multiplica el p-valor por la cantidad de comparaciones (Bonferroni)
/// para no encontrar diferencias "por casualidad" al hacer muchas pruebas.
TablaResultado _comparacionesBonferroni(
  List<List<double>> grupos,
  List<String> nombres,
  String Function(String) textoDeValor,
  double mediaCuadraticaDentro,
  double glDentro,
) {
  final k = grupos.length;
  final cantidadDeComparaciones = k * (k - 1) ~/ 2;
  final filas = <List<String>>[];

  for (var i = 0; i < k; i++) {
    for (var j = i + 1; j < k; j++) {
      final diferencia = calcularMedia(grupos[i]) - calcularMedia(grupos[j]);
      final errorEstandar = sqrt(mediaCuadraticaDentro * (1 / grupos[i].length + 1 / grupos[j].length));
      final t = diferencia / errorEstandar;

      var pAjustado = pValorT(t, glDentro) * cantidadDeComparaciones;
      if (pAjustado > 1) {
        pAjustado = 1;
      }

      filas.add([
        '${textoDeValor(nombres[i])} vs ${textoDeValor(nombres[j])}',
        formatear(diferencia),
        formatear(errorEstandar),
        formatearPValor(pAjustado),
        pAjustado < 0.05 ? 'Sí' : 'No',
      ]);
    }
  }

  return TablaResultado(
    titulo: 'Comparaciones entre pares (Bonferroni)',
    encabezados: ['Grupos', 'Dif. de medias', 'Error estándar', 'p ajustado', '¿Distintos?'],
    filas: filas,
    nota: 'p ajustado = p × $cantidadDeComparaciones comparaciones (máximo 1).',
  );
}

/// Escala orientativa de Cohen para η².
String _describirEta(double eta) {
  if (eta >= 0.14) {
    return 'efecto grande';
  }
  if (eta >= 0.06) {
    return 'efecto mediano';
  }
  if (eta >= 0.01) {
    return 'efecto pequeño';
  }
  return 'efecto casi nulo';
}
