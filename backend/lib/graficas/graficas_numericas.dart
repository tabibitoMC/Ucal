// Gráficas para variables numéricas: histograma, diagrama de caja
// y barras de medias por grupo.

import '../estadistica/calculos_basicos.dart';
import '../estadistica/formato.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'agrupar.dart';

/// Valor que significa "no se eligió variable" en una entrada opcional.
const sinVariable = -1;

Resultado graficaHistograma(Dataset datos, int columna) {
  final variable = datos.variables[columna];
  final valores = datos.columnaComoNumeros(columna);
  final titulo = 'Histograma: ${variable.nombreVisible}';

  if (valores.length < 3) {
    return Resultado(titulo: titulo, tablas: [], advertencias: ['Se necesitan al menos 3 valores numéricos.']);
  }

  final media = calcularMedia(valores);
  final desviacion = calcularDesviacion(valores);

  return Resultado(
    titulo: titulo,
    tablas: [
      TablaResultado(
        titulo: 'Resumen',
        encabezados: ['N', 'Media', 'Desv. estándar'],
        filas: [
          ['${valores.length}', formatear(media), formatear(desviacion)],
        ],
      ),
    ],
    interpretacion: 'La curva muestra cómo se verían los datos si fueran normales '
        '(media ${formatear(media, decimales: 2)}, desviación ${formatear(desviacion, decimales: 2)}). '
        'Si las barras se alejan mucho de la curva, los datos podrían no ser normales.',
    grafica: DatosGrafica(
      tipo: TipoGrafica.histograma,
      titulo: titulo,
      tituloEjeX: variable.nombreVisible,
      tituloEjeY: 'Frecuencia',
      valores: valores,
      mostrarCurvaNormal: true,
    ),
  );
}

/// Diagrama de caja. Si [columnaGrupo] es [sinVariable], dibuja una sola caja;
/// si no, una caja por grupo.
Resultado graficaCaja(Dataset datos, int columna, int columnaGrupo) {
  final variable = datos.variables[columna];
  var titulo = 'Diagrama de caja: ${variable.nombreVisible}';

  // Paso 1: separar los valores en grupos (o un solo grupo con todo).
  final grupos = <String, List<double>>{};
  if (columnaGrupo == sinVariable) {
    grupos[variable.nombreVisible] = datos.columnaComoNumeros(columna);
  } else {
    final variableGrupo = datos.variables[columnaGrupo];
    titulo = '$titulo por ${variableGrupo.nombreVisible}';

    final porGrupo = valoresPorGrupo(datos, columna, columnaGrupo);
    for (final grupo in categoriasOrdenadas(porGrupo.keys)) {
      grupos[variableGrupo.textoDeValor(grupo)] = porGrupo[grupo]!;
    }
  }

  // Paso 2: calcular la caja de cada grupo.
  final cajas = <ResumenCaja>[];
  final filas = <List<String>>[];
  var totalAtipicos = 0;

  for (final nombre in grupos.keys) {
    final valores = grupos[nombre]!;

    // Con menos de 4 datos no tiene sentido una caja.
    if (valores.length < 4) {
      continue;
    }

    final caja = calcularCaja(nombre, valores);
    cajas.add(caja);
    totalAtipicos += caja.atipicos.length;
    filas.add([
      nombre,
      '${valores.length}',
      formatear(caja.q1),
      formatear(caja.mediana),
      formatear(caja.q3),
      '${caja.atipicos.length}',
    ]);
  }

  if (cajas.isEmpty) {
    return Resultado(titulo: titulo, tablas: [], advertencias: ['Cada grupo necesita al menos 4 valores numéricos.']);
  }

  return Resultado(
    titulo: titulo,
    tablas: [
      TablaResultado(
        titulo: 'Valores de la caja',
        encabezados: ['Grupo', 'N', 'Q1', 'Mediana', 'Q3', 'Atípicos'],
        filas: filas,
        nota: 'Los bigotes llegan hasta el dato más lejano dentro de 1.5 × (Q3 − Q1). '
            'Los puntos fuera de eso son valores atípicos.',
      ),
    ],
    advertencias: [
      if (totalAtipicos > 0) 'Hay $totalAtipicos valor(es) atípico(s). Revisa si son errores de tipeo.',
    ],
    grafica: DatosGrafica(
      tipo: TipoGrafica.caja,
      titulo: titulo,
      tituloEjeY: variable.nombreVisible,
      cajas: cajas,
    ),
  );
}

/// Calcula los números de una caja con la regla de Tukey (la de SPSS).
ResumenCaja calcularCaja(String etiqueta, List<double> valores) {
  final q1 = calcularPercentil(valores, 25);
  final mediana = calcularPercentil(valores, 50);
  final q3 = calcularPercentil(valores, 75);

  // Límites: más allá de 1.5 veces el rango intercuartílico es atípico.
  final rangoIntercuartilico = q3 - q1;
  final limiteInferior = q1 - 1.5 * rangoIntercuartilico;
  final limiteSuperior = q3 + 1.5 * rangoIntercuartilico;

  // Los bigotes llegan al dato real más lejano que está dentro de los límites.
  var bigoteInferior = mediana;
  var bigoteSuperior = mediana;
  final atipicos = <double>[];

  for (final valor in valores) {
    final esAtipico = valor < limiteInferior || valor > limiteSuperior;
    if (esAtipico) {
      atipicos.add(valor);
      continue;
    }
    if (valor < bigoteInferior) {
      bigoteInferior = valor;
    }
    if (valor > bigoteSuperior) {
      bigoteSuperior = valor;
    }
  }

  return ResumenCaja(
    etiqueta: etiqueta,
    bigoteInferior: bigoteInferior,
    q1: q1,
    mediana: mediana,
    q3: q3,
    bigoteSuperior: bigoteSuperior,
    atipicos: atipicos,
  );
}

/// Barras con la media de una variable numérica en cada grupo.
Resultado graficaMediasPorGrupo(Dataset datos, int columna, int columnaGrupo) {
  final variable = datos.variables[columna];
  final variableGrupo = datos.variables[columnaGrupo];
  final titulo = 'Media de ${variable.nombreVisible} por ${variableGrupo.nombreVisible}';

  final porGrupo = valoresPorGrupo(datos, columna, columnaGrupo);
  if (porGrupo.isEmpty) {
    return Resultado(titulo: titulo, tablas: [], advertencias: ['No hay filas con ambas variables.']);
  }

  final etiquetas = <String>[];
  final medias = <double>[];
  final filas = <List<String>>[];

  for (final grupo in categoriasOrdenadas(porGrupo.keys)) {
    final valores = porGrupo[grupo]!;
    final media = calcularMedia(valores);
    final nombre = variableGrupo.textoDeValor(grupo);

    etiquetas.add(nombre);
    medias.add(media);
    filas.add([nombre, '${valores.length}', formatear(media)]);
  }

  return Resultado(
    titulo: titulo,
    tablas: [
      TablaResultado(titulo: 'Medias', encabezados: [variableGrupo.nombreVisible, 'N', 'Media'], filas: filas),
    ],
    interpretacion: 'Las barras solo muestran las medias. Para saber si la diferencia es '
        'significativa usa la Prueba t (2 grupos).',
    grafica: DatosGrafica(
      tipo: TipoGrafica.barrasComparativas,
      titulo: titulo,
      tituloEjeX: variableGrupo.nombreVisible,
      tituloEjeY: 'Media de ${variable.nombreVisible}',
      etiquetas: etiquetas,
      alturas: medias,
    ),
  );
}
