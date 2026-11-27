// Catálogo de análisis disponibles.
//
// Aquí se registra cada análisis UNA sola vez. La interfaz lee esta lista para
// dibujar las tarjetas y pedir las variables, así que para agregar un análisis
// nuevo solo hay que: (1) escribir su archivo y (2) agregarlo aquí.

import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import '../modelos/variable.dart';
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

  const DefinicionAnalisis({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.categoria,
    required this.entradas,
  });
}

const catalogoDeAnalisis = [
  DefinicionAnalisis(
    id: 'descriptivos',
    nombre: 'Descriptivos',
    descripcion: 'Media, mediana, desviación, cuartiles, asimetría y curtosis.',
    categoria: 'Descriptiva',
    entradas: [
      EntradaAnalisis(
        nombre: 'Variable',
        ayuda: 'Variable numérica a describir',
        soloNumericas: true,
      ),
    ],
  ),
  DefinicionAnalisis(
    id: 'frecuencias',
    nombre: 'Frecuencias',
    descripcion: 'Cuántas veces aparece cada valor, con porcentajes.',
    categoria: 'Descriptiva',
    entradas: [
      EntradaAnalisis(
        nombre: 'Variable',
        ayuda: 'Cualquier variable, ideal si es categórica',
      ),
    ],
  ),
  DefinicionAnalisis(
    id: 'prueba_t',
    nombre: 'Prueba t independiente',
    descripcion: 'Compara la media de dos grupos (incluye Levene y Welch).',
    categoria: 'Comparar medias',
    entradas: [
      EntradaAnalisis(
        nombre: 'Variable de prueba',
        ayuda: 'Lo que quieres comparar (numérica)',
        soloNumericas: true,
      ),
      EntradaAnalisis(
        nombre: 'Variable de agrupación',
        ayuda: 'Debe tener exactamente 2 grupos',
      ),
    ],
  ),
  DefinicionAnalisis(
    id: 'correlacion',
    nombre: 'Correlación de Pearson',
    descripcion: 'Mide si dos variables numéricas se mueven juntas.',
    categoria: 'Relaciones',
    entradas: [
      EntradaAnalisis(nombre: 'Variable X', ayuda: 'Primera variable', soloNumericas: true),
      EntradaAnalisis(nombre: 'Variable Y', ayuda: 'Segunda variable', soloNumericas: true),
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
