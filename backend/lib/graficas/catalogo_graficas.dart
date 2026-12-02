// Catálogo de gráficas (como el "Generador de gráficos" de SPSS).
//
// Igual que el catálogo de análisis: para agregar una gráfica nueva, escribe
// su función y regístrala aquí. La pantalla "Gráficas" la muestra sola.

import '../estadistica/catalogo.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'graficas_3d.dart';
import 'graficas_categoricas.dart';
import 'graficas_intervalos.dart';
import 'graficas_normalidad.dart';
import 'graficas_numericas.dart';
import 'graficas_relacion.dart';

// Reutilizamos DefinicionAnalisis: una gráfica también tiene nombre,
// descripción, categoría y variables que pide.
const catalogoDeGraficas = [
  // --- Categóricas ---
  DefinicionAnalisis(
    id: 'barras',
    ejemplo: '¿Cuántos alumnos hay por carrera?',
    nombre: 'Barras',
    descripcion: 'Cuántos casos hay en cada categoría.',
    categoria: 'Categorías',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Categórica. Ej: carrera, sexo')],
  ),
  DefinicionAnalisis(
    id: 'barras_agrupadas',
    ejemplo: '¿Cuántos hombres y mujeres hay en cada carrera?',
    nombre: 'Barras agrupadas',
    descripcion: 'Cruza dos variables: una en el eje y otra por colores.',
    categoria: 'Categorías',
    entradas: [
      EntradaAnalisis(nombre: 'Eje X', ayuda: 'Categorías del eje horizontal. Ej: carrera'),
      EntradaAnalisis(nombre: 'Colores', ayuda: 'Un color por categoría. Ej: sexo'),
    ],
  ),
  DefinicionAnalisis(
    id: 'circular',
    ejemplo: '¿Qué porcentaje de alumnos es de cada turno?',
    nombre: 'Circular',
    descripcion: 'El clásico "pastel": cada porción es un porcentaje del total.',
    categoria: 'Categorías',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Mejor con pocas categorías (≤ 7)')],
  ),
  DefinicionAnalisis(
    id: 'anillo',
    ejemplo: '¿Qué porcentaje respondió cada opción?',
    nombre: 'Anillo',
    descripcion: 'Como el circular, con el centro vacío. Más moderno.',
    categoria: 'Categorías',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Mejor con pocas categorías (≤ 7)')],
  ),
  DefinicionAnalisis(
    id: 'lineas',
    ejemplo: '¿Cuántos marcaron 1, 2, 3, 4 o 5 de satisfacción?',
    nombre: 'Líneas',
    descripcion: 'Polígono de frecuencias. Ideal para variables ordinales.',
    categoria: 'Categorías',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Ordinal. Ej: satisfacción del 1 al 5')],
  ),

  // --- Numéricas ---
  DefinicionAnalisis(
    id: 'histograma',
    ejemplo: '¿Cómo se reparten las notas? ¿Parecen normales?',
    nombre: 'Histograma',
    descripcion: 'Forma de la distribución, con la curva normal encima.',
    categoria: 'Distribución',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Numérica. Ej: nota, edad', soloNumericas: true)],
  ),
  DefinicionAnalisis(
    id: 'poligono',
    ejemplo: '¿Cómo es la forma de la distribución de las edades?',
    nombre: 'Polígono de frecuencias',
    descripcion: 'Une las marcas de clase de cada intervalo (datos agrupados).',
    categoria: 'Distribución',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Numérica. Ej: edad, espera', soloNumericas: true)],
  ),
  DefinicionAnalisis(
    id: 'ojiva',
    ejemplo: '¿Qué porcentaje esperó menos de 30 minutos?',
    nombre: 'Ojiva',
    descripcion: 'Frecuencia acumulada (Hi %) en cada límite superior.',
    categoria: 'Distribución',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Numérica. Ej: edad, espera', soloNumericas: true)],
  ),
  DefinicionAnalisis(
    id: 'caja',
    ejemplo: '¿Hay notas atípicas? ¿Qué turno tiene notas más altas?',
    nombre: 'Diagrama de caja',
    descripcion: 'Mediana, cuartiles y atípicos. Separa por grupos.',
    categoria: 'Distribución',
    entradas: [
      EntradaAnalisis(nombre: 'Variable', ayuda: 'Numérica. Ej: nota, edad', soloNumericas: true),
      EntradaAnalisis(nombre: 'Agrupar por', ayuda: 'Opcional: una caja por grupo. Ej: turno', opcional: true),
    ],
  ),
  DefinicionAnalisis(
    id: 'medias',
    ejemplo: '¿Cuál es la nota promedio de cada carrera?',
    nombre: 'Barras de medias',
    descripcion: 'La media de una variable numérica en cada grupo.',
    categoria: 'Distribución',
    entradas: [
      EntradaAnalisis(nombre: 'Variable', ayuda: 'Numérica. Ej: nota, edad', soloNumericas: true),
      EntradaAnalisis(nombre: 'Grupos', ayuda: 'Categórica. Ej: carrera, sexo'),
    ],
  ),

  // --- Relación ---
  DefinicionAnalisis(
    id: 'dispersion',
    ejemplo: '¿Las horas de estudio y la nota van juntas?',
    nombre: 'Dispersión',
    descripcion: 'Un punto por caso. Sin grupos dibuja la recta de regresión.',
    categoria: 'Relación y normalidad',
    entradas: [
      EntradaAnalisis(nombre: 'Eje X', ayuda: 'Numérica. Ej: horas de estudio', soloNumericas: true),
      EntradaAnalisis(nombre: 'Eje Y', ayuda: 'Numérica. Ej: nota', soloNumericas: true),
      EntradaAnalisis(nombre: 'Colorear por', ayuda: 'Opcional: un color por grupo. Ej: turno', opcional: true),
    ],
  ),
  DefinicionAnalisis(
    id: 'qq',
    ejemplo: '¿Puedo usar una prueba t con estas notas?',
    nombre: 'Q-Q normal',
    descripcion: '¿Son normales? Los puntos deben seguir la diagonal.',
    categoria: 'Relación y normalidad',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Numérica. Ej: nota, edad', soloNumericas: true)],
  ),
  DefinicionAnalisis(
    id: 'pp',
    ejemplo: '¿Mis datos siguen una distribución normal?',
    nombre: 'P-P normal',
    descripcion: 'Igual que el Q-Q pero con probabilidades acumuladas.',
    categoria: 'Relación y normalidad',
    entradas: [EntradaAnalisis(nombre: 'Variable', ayuda: 'Numérica. Ej: nota, edad', soloNumericas: true)],
  ),
  // --- 3D ---
  DefinicionAnalisis(
    id: 'barras_3d',
    ejemplo: '¿Qué red social usa cada ciclo? (vista en 3D)',
    nombre: 'Barras 3D',
    descripcion: 'Recuento de dos variables categóricas en barras 3D. Arrástrala para girarla.',
    categoria: '3D',
    entradas: [
      EntradaAnalisis(nombre: 'Eje X', ayuda: 'Categórica. Ej: ciclo'),
      EntradaAnalisis(nombre: 'Eje de profundidad', ayuda: 'Categórica. Ej: red social'),
    ],
  ),
  DefinicionAnalisis(
    id: 'dispersion_3d',
    ejemplo: '¿La nota depende de las horas de estudio y de la edad a la vez?',
    nombre: 'Dispersión 3D',
    descripcion: 'Un punto por caso con tres variables numéricas. Arrástrala para girarla.',
    categoria: '3D',
    entradas: [
      EntradaAnalisis(nombre: 'Eje X', ayuda: 'Numérica. Ej: horas de estudio', soloNumericas: true),
      EntradaAnalisis(nombre: 'Eje Y (vertical)', ayuda: 'Numérica. Ej: promedio', soloNumericas: true),
      EntradaAnalisis(nombre: 'Eje de profundidad', ayuda: 'Numérica. Ej: edad', soloNumericas: true),
    ],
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
    case 'poligono':
      return graficaPoligono(datos, columnas[0]);
    case 'ojiva':
      return graficaOjiva(datos, columnas[0]);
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
    case 'barras_3d':
      return graficaBarrasAgrupadas(datos, columnas[0], columnas[1], tipo: TipoGrafica.barras3d);
    case 'dispersion_3d':
      return graficaDispersion3D(datos, columnas[0], columnas[1], columnas[2]);
    default:
      throw ArgumentError('Gráfica desconocida: $id');
  }
}
