// Catálogo de gráficas (como el "Generador de gráficos" de SPSS).
//
// Igual que el catálogo de análisis: para agregar una gráfica nueva, escribe
// su función y regístrala aquí. La pantalla "Gráficas" la muestra sola.

import '../estadistica/catalogo.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'graficas_categoricas.dart';
import 'graficas_normalidad.dart';
import 'graficas_numericas.dart';
import 'graficas_relacion.dart';

// Reutilizamos DefinicionAnalisis: una gráfica también tiene nombre,
// descripción, categoría y variables que pide.
const catalogoDeGraficas = [
  // --- Categóricas ---
  DefinicionAnalisis(
    id: 'barras',
    nombre: 'Barras',
    descripcion: 'Cuántos casos hay en cada categoría.',
    categoria: 'Categorías',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Variable categórica')],
  ),
  DefinicionAnalisis(
    id: 'barras_agrupadas',
    nombre: 'Barras agrupadas',
    descripcion: 'Cruza dos variables: una en el eje y otra por colores.',
    categoria: 'Categorías',
    entradas: [
      EntradaAnalisis(nombre: 'Eje X', ayuda: 'Categorías del eje horizontal'),
      EntradaAnalisis(nombre: 'Colores', ayuda: 'Una barra de color por categoría'),
    ],
  ),
  DefinicionAnalisis(
    id: 'circular',
    nombre: 'Circular',
    descripcion: 'El clásico "pastel": cada porción es un porcentaje del total.',
    categoria: 'Categorías',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Mejor con pocas categorías (≤ 7)')],
  ),
  DefinicionAnalisis(
    id: 'anillo',
    nombre: 'Anillo',
    descripcion: 'Como el circular, con el centro vacío. Más moderno.',
    categoria: 'Categorías',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Mejor con pocas categorías (≤ 7)')],
  ),
  DefinicionAnalisis(
    id: 'lineas',
    nombre: 'Líneas',
    descripcion: 'Polígono de frecuencias. Ideal para variables ordinales.',
    categoria: 'Categorías',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Ordinal o numérica discreta')],
  ),

  // --- Numéricas ---
  DefinicionAnalisis(
    id: 'histograma',
    nombre: 'Histograma',
    descripcion: 'Forma de la distribución, con la curva normal encima.',
    categoria: 'Distribución',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Variable numérica', soloNumericas: true)],
  ),
  DefinicionAnalisis(
    id: 'caja',
    nombre: 'Diagrama de caja',
    descripcion: 'Mediana, cuartiles y atípicos. Separa por grupos.',
    categoria: 'Distribución',
    entradas: [
      EntradaAnalisis(nombre: 'Variable', ayuda: 'Variable numérica', soloNumericas: true),
      EntradaAnalisis(nombre: 'Agrupar por', ayuda: 'Opcional: una caja por grupo', opcional: true),
    ],
  ),
  DefinicionAnalisis(
    id: 'medias',
    nombre: 'Barras de medias',
    descripcion: 'La media de una variable numérica en cada grupo.',
    categoria: 'Distribución',
    entradas: [
      EntradaAnalisis(nombre: 'Variable', ayuda: 'Variable numérica', soloNumericas: true),
      EntradaAnalisis(nombre: 'Grupos', ayuda: 'Variable categórica'),
    ],
  ),

  // --- Relación ---
  DefinicionAnalisis(
    id: 'dispersion',
    nombre: 'Dispersión',
    descripcion: 'Un punto por caso. Sin grupos dibuja la recta de regresión.',
    categoria: 'Relación y normalidad',
    entradas: [
      EntradaAnalisis(nombre: 'Eje X', ayuda: 'Variable numérica', soloNumericas: true),
      EntradaAnalisis(nombre: 'Eje Y', ayuda: 'Variable numérica', soloNumericas: true),
      EntradaAnalisis(nombre: 'Colorear por', ayuda: 'Opcional: un color por grupo', opcional: true),
    ],
  ),
  DefinicionAnalisis(
    id: 'qq',
    nombre: 'Q-Q normal',
    descripcion: '¿Son normales? Los puntos deben seguir la diagonal.',
    categoria: 'Relación y normalidad',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Variable numérica', soloNumericas: true)],
  ),
  DefinicionAnalisis(
    id: 'pp',
    nombre: 'P-P normal',
    descripcion: 'Igual que el Q-Q pero con probabilidades acumuladas.',
    categoria: 'Relación y normalidad',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Variable numérica', soloNumericas: true)],
  ),
];

/// Genera una gráfica del catálogo con las columnas elegidas.
/// Una entrada opcional sin elegir llega como [sinVariable] (-1).
Resultado generarGrafica(String id, Dataset datos, List<int> columnas) {
  switch (id) {
    case 'barras':
      return graficaDeCategorias(datos, columnas[0], TipoGrafica.barras);
    case 'barras_agrupadas':
      return graficaBarrasAgrupadas(datos, columnas[0], columnas[1]);
    case 'circular':
      return graficaDeCategorias(datos, columnas[0], TipoGrafica.circular);
    case 'anillo':
      return graficaDeCategorias(datos, columnas[0], TipoGrafica.anillo);
    case 'lineas':
      return graficaDeCategorias(datos, columnas[0], TipoGrafica.lineas);
    case 'histograma':
      return graficaHistograma(datos, columnas[0]);
    case 'caja':
      return graficaCaja(datos, columnas[0], columnas[1]);
    case 'medias':
      return graficaMediasPorGrupo(datos, columnas[0], columnas[1]);
    case 'dispersion':
      return graficaDispersion(datos, columnas[0], columnas[1], columnas[2]);
    case 'qq':
      return graficaQQ(datos, columnas[0]);
    case 'pp':
      return graficaPP(datos, columnas[0]);
    default:
      throw ArgumentError('Gráfica desconocida: $id');
  }
}
