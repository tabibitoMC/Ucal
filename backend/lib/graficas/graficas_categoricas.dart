// Gráficas para variables categóricas: barras, circular, anillo, líneas
// y barras agrupadas.

import '../estadistica/formato.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'agrupar.dart';

/// Barras, circular, anillo o líneas: todas usan el mismo conteo de categorías.
/// Solo cambia el [tipo] de dibujo.
Resultado graficaDeCategorias(Dataset datos, int columna, TipoGrafica tipo) {
  final variable = datos.variables[columna];
  final conteo = contarCategorias(datos, columna);
  final titulo = '${_nombreDelTipo(tipo)}: ${variable.nombreVisible}';

  if (conteo.isEmpty) {
    return Resultado(titulo: titulo, tablas: [], advertencias: ['La variable no tiene valores.']);
  }

  // Paso 1: categorías en orden, con su frecuencia y porcentaje.
  final categorias = categoriasOrdenadas(conteo.keys);
  var total = 0;
  for (final frecuencia in conteo.values) {
    total += frecuencia;
  }

  final etiquetas = <String>[];
  final alturas = <double>[];
  final filas = <List<String>>[];

  for (final categoria in categorias) {
    final frecuencia = conteo[categoria]!;
    final nombre = variable.textoDeValor(categoria);

    etiquetas.add(nombre);
    alturas.add(frecuencia.toDouble());
    filas.add([nombre, '$frecuencia', '${formatear(frecuencia / total * 100, decimales: 1)} %']);
  }

  // Paso 2: avisos según el tipo de gráfica.
  final advertencias = <String>[];
  final esPastel = tipo == TipoGrafica.circular || tipo == TipoGrafica.anillo;

  if (esPastel && categorias.length > 7) {
    advertencias.add(
      'Un gráfico circular con ${categorias.length} categorías es difícil de leer. '
      'Las barras suelen funcionar mejor.',
    );
  }
  if (categorias.length > 20) {
    advertencias.add(
      'Hay ${categorias.length} valores distintos. Si es una variable numérica continua, '
      'usa un histograma.',
    );
  }

  return Resultado(
    titulo: titulo,
    tablas: [
      TablaResultado(
        titulo: 'Datos de la gráfica',
        encabezados: [variable.nombreVisible, 'Frecuencia', 'Porcentaje'],
        filas: filas,
      ),
    ],
    advertencias: advertencias,
    grafica: DatosGrafica(
      tipo: tipo,
      titulo: titulo,
      tituloEjeX: variable.nombreVisible,
      tituloEjeY: 'Frecuencia',
      etiquetas: etiquetas,
      alturas: alturas,
    ),
  );
}

/// Barras agrupadas: cruza dos variables categóricas.
/// Ejemplo: carrera (eje X) × sexo (un color por sexo).
/// Con [tipo] = barras3d, los mismos recuentos se dibujan como barras en 3D
/// (una fila de barras por cada categoría de la segunda variable).
Resultado graficaBarrasAgrupadas(
  Dataset datos,
  int columnaEjeX,
  int columnaColor, {
  TipoGrafica tipo = TipoGrafica.barrasAgrupadas,
}) {
  final variableX = datos.variables[columnaEjeX];
  final variableColor = datos.variables[columnaColor];
  final nombre = tipo == TipoGrafica.barras3d ? 'Barras 3D' : 'Barras agrupadas';
  final titulo = '$nombre: ${variableX.nombreVisible} por ${variableColor.nombreVisible}';

  // Paso 1: contar cada combinación. Llave: "categoríaX|categoríaColor".
  final conteo = <String, int>{};
  final categoriasX = <String>{};
  final categoriasColor = <String>{};

  for (final fila in datos.filas) {
    final valorX = fila[columnaEjeX];
    final valorColor = fila[columnaColor];

    if (valorX.isEmpty || valorColor.isEmpty) {
      continue;
    }

    categoriasX.add(valorX);
    categoriasColor.add(valorColor);
    final llave = '$valorX|$valorColor';
    conteo[llave] = (conteo[llave] ?? 0) + 1;
  }

  if (conteo.isEmpty) {
    return Resultado(titulo: titulo, tablas: [], advertencias: ['No hay filas con ambas variables.']);
  }

  final ordenX = categoriasOrdenadas(categoriasX);
  final ordenColor = categoriasOrdenadas(categoriasColor);

  // Paso 2: una serie por cada categoría de color.
  final series = <SerieGrafica>[];
  for (final categoriaColor in ordenColor) {
    final valores = <double>[];
    for (final categoriaX in ordenX) {
      valores.add((conteo['$categoriaX|$categoriaColor'] ?? 0).toDouble());
    }
    series.add(SerieGrafica(variableColor.textoDeValor(categoriaColor), valores));
  }

  // Paso 3: tabla cruzada con los mismos números.
  final etiquetasX = <String>[];
  for (final categoriaX in ordenX) {
    etiquetasX.add(variableX.textoDeValor(categoriaX));
  }

  final filas = <List<String>>[];
  for (var i = 0; i < ordenX.length; i++) {
    final fila = [etiquetasX[i]];
    for (final serie in series) {
      fila.add(formatearValor(serie.valores[i]));
    }
    filas.add(fila);
  }

  final encabezados = [variableX.nombreVisible];
  for (final serie in series) {
    encabezados.add(serie.nombre);
  }

  return Resultado(
    titulo: titulo,
    tablas: [TablaResultado(titulo: 'Tabla cruzada (recuento)', encabezados: encabezados, filas: filas)],
    advertencias: [
      if (ordenColor.length > 6)
        '${variableColor.nombreVisible} tiene ${ordenColor.length} categorías: demasiados colores para leer bien.',
    ],
    grafica: DatosGrafica(
      tipo: tipo,
      titulo: titulo,
      tituloEjeX: variableX.nombreVisible,
      tituloEjeY: 'Recuento',
      tituloEjeZ: variableColor.nombreVisible,
      etiquetas: etiquetasX,
      series: series,
    ),
  );
}

String _nombreDelTipo(TipoGrafica tipo) {
  switch (tipo) {
    case TipoGrafica.circular:
      return 'Gráfico circular';
    case TipoGrafica.anillo:
      return 'Gráfico de anillo';
    case TipoGrafica.lineas:
      return 'Gráfico de líneas';
    default:
      return 'Gráfico de barras';
  }
}
