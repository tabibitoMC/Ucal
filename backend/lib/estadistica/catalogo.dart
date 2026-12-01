// Catálogo de análisis disponibles.
//
// Aquí se registra cada análisis UNA sola vez. La interfaz lee esta lista para
// dibujar las tarjetas y pedir las variables, así que para agregar un análisis
// nuevo solo hay que: (1) escribir su archivo y (2) agregarlo aquí.

import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import '../modelos/variable.dart';
import 'anova.dart';
import 'chi_cuadrado.dart';
import 'correlacion.dart';
import 'descriptivos.dart';
import 'frecuencias.dart';
import 'prueba_t.dart';

/// Una variable que el análisis le pide al usuario.
class EntradaAnalisis {
  final String nombre;
  final String ayuda;

  /// Si es true, solo se ofrecen variables numéricas en el selector.
  final bool soloNumericas;

  /// Si es true, el usuario puede dejarla vacía (llega como -1).
  final bool opcional;

  const EntradaAnalisis({
    required this.nombre,
    required this.ayuda,
    this.soloNumericas = false,
    this.opcional = false,
  });
}

class DefinicionAnalisis {
  final String id;
  final String nombre;
  final String descripcion;
  final String categoria;
  final List<EntradaAnalisis> entradas;

  /// Una pregunta de ejemplo que responde, para saber cuándo usarlo.
  /// Ej: "¿Cuál es la nota promedio del salón?"
  final String ejemplo;

  const DefinicionAnalisis({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.categoria,
    required this.entradas,
    this.ejemplo = '',
  });
}

const catalogoDeAnalisis = [
  DefinicionAnalisis(
    id: 'descriptivos',
    ejemplo: '¿Cuál es la nota promedio del salón y qué tan dispersas están?',
    nombre: 'Descriptivos',
    descripcion: 'Media, mediana, desviación, cuartiles, asimetría y curtosis.',
    categoria: 'Descriptiva',
    entradas: [
      EntradaAnalisis(
        nombre: 'Variable',
        ayuda: 'Una variable numérica. Ej: nota, edad, peso',
        soloNumericas: true,
      ),
    ],
  ),
  DefinicionAnalisis(
    id: 'frecuencias',
    ejemplo: '¿Cuántos alumnos hay de cada carrera?',
    nombre: 'Frecuencias',
    descripcion: 'Cuántas veces aparece cada valor, con porcentajes.',
    categoria: 'Descriptiva',
    entradas: [
      EntradaAnalisis(
        nombre: 'Variable',
        ayuda: 'Mejor si es categórica. Ej: carrera, sexo, turno',
      ),
    ],
  ),
  DefinicionAnalisis(
    id: 'prueba_t',
    ejemplo: '¿Los del turno mañana sacan más nota que los de la noche?',
    nombre: 'Prueba t independiente',
    descripcion: 'Compara la media de dos grupos (incluye Levene y Welch).',
    categoria: 'Comparar medias',
    entradas: [
      EntradaAnalisis(
        nombre: 'Variable de prueba',
        ayuda: 'Lo que comparas (numérica). Ej: nota',
        soloNumericas: true,
      ),
      EntradaAnalisis(
        nombre: 'Variable de agrupación',
        ayuda: 'Debe tener exactamente 2 grupos. Ej: sexo, turno',
      ),
    ],
  ),
  DefinicionAnalisis(
    id: 'anova',
    ejemplo: '¿La nota es distinta entre Sistemas, Industrial y Civil?',
    nombre: 'ANOVA de un factor',
    descripcion: 'Compara la media de 3 o más grupos (con Levene y Bonferroni).',
    categoria: 'Comparar medias',
    entradas: [
      EntradaAnalisis(
        nombre: 'Variable dependiente',
        ayuda: 'Lo que comparas (numérica). Ej: nota',
        soloNumericas: true,
      ),
      EntradaAnalisis(
        nombre: 'Factor (grupos)',
        ayuda: 'Variable con los grupos. Ej: carrera, turno',
      ),
    ],
  ),
  DefinicionAnalisis(
    id: 'chi_cuadrado',
    ejemplo: '¿La carrera que eligen depende del sexo?',
    nombre: 'Tabla cruzada y Chi-cuadrado',
    descripcion: '¿Dos variables categóricas están relacionadas? Incluye V de Cramer.',
    categoria: 'Relaciones',
    entradas: [
      EntradaAnalisis(nombre: 'Filas', ayuda: 'Categórica. Ej: carrera'),
      EntradaAnalisis(nombre: 'Columnas', ayuda: 'Categórica. Ej: sexo'),
    ],
  ),
  DefinicionAnalisis(
    id: 'correlacion',
    ejemplo: '¿A más horas de estudio, mejor nota?',
    nombre: 'Correlación de Pearson',
    descripcion: 'Mide si dos variables numéricas se mueven juntas.',
    categoria: 'Relaciones',
    entradas: [
      EntradaAnalisis(nombre: 'Variable X', ayuda: 'Numérica. Ej: horas de estudio', soloNumericas: true),
      EntradaAnalisis(nombre: 'Variable Y', ayuda: 'Numérica. Ej: nota', soloNumericas: true),
    ],
  ),
];

/// Ejecuta un análisis del catálogo con las columnas elegidas por el usuario.
Resultado ejecutarAnalisis(String id, Dataset datos, List<int> columnas) {
  switch (id) {
    case 'descriptivos':
      return analizarDescriptivos(datos, columnas[0]);
    case 'frecuencias':
      return analizarFrecuencias(datos, columnas[0]);
    case 'prueba_t':
      return pruebaTIndependiente(datos, columnas[0], columnas[1]);
    case 'correlacion':
      return correlacionPearson(datos, columnas[0], columnas[1]);
    case 'anova':
      return anovaUnFactor(datos, columnas[0], columnas[1]);
    case 'chi_cuadrado':
      return chiCuadrado(datos, columnas[0], columnas[1]);
    default:
      throw ArgumentError('Análisis desconocido: $id');
  }
}

/// Indica si una variable se puede elegir en una entrada del análisis.
bool variableEsCompatible(EntradaAnalisis entrada, Variable variable) {
  if (entrada.soloNumericas) {
    return variable.tipo == TipoVariable.numerica;
  }
  return true;
}
