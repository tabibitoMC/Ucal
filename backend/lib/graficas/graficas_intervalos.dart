// Gráficas de datos agrupados en intervalos: polígono de frecuencias y ojiva.
// Usan los mismos intervalos que la "Tabla por intervalos" (Sturges).

import '../estadistica/formato.dart';
import '../estadistica/intervalos_de_clase.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';

/// Polígono de frecuencias: une las marcas de clase (xi, fi).
/// Se agrega una marca vacía antes y después para que toque el eje, como en clase.
Resultado graficaPoligono(Dataset datos, int columna) {
  final nombre = datos.variables[columna].nombreVisible;
  final valores = datos.columnaComoNumeros(columna);
  if (valores.length < 5) {
    return _sinDatos('Polígono de frecuencias', valores.length);
  }

  final tabla = construirIntervalosDeClase(valores);
  final etiquetas = <String>[];
  final alturas = <double>[];

  etiquetas.add(formatearCorto(tabla.intervalos.first.marca - tabla.amplitud));
  alturas.add(0);
  for (final intervalo in tabla.intervalos) {
    etiquetas.add(formatearCorto(intervalo.marca));
    alturas.add(intervalo.frecuencia.toDouble());
  }
  etiquetas.add(formatearCorto(tabla.intervalos.last.marca + tabla.amplitud));
  alturas.add(0);

  return Resultado(
    titulo: 'Polígono de frecuencias de $nombre',
    tablas: [],
    interpretacion: 'Cada punto es la marca de clase (xi) de un intervalo y su altura, '
        'la cantidad de casos (fi). Se usaron ${tabla.k} intervalos de amplitud '
        '${formatearCorto(tabla.amplitud)}.',
    grafica: DatosGrafica(
      tipo: TipoGrafica.lineas,
      titulo: 'Polígono de frecuencias de $nombre',
      tituloEjeX: '$nombre (marca de clase)',
      tituloEjeY: 'Frecuencia (fi)',
      etiquetas: etiquetas,
      alturas: alturas,
    ),
  );
}

/// Ojiva: frecuencia acumulada (Fi) en cada límite superior.
/// Sirve para leer "cuántos casos hay por debajo de tal valor".
Resultado graficaOjiva(Dataset datos, int columna) {
  final nombre = datos.variables[columna].nombreVisible;
  final valores = datos.columnaComoNumeros(columna);
  if (valores.length < 5) {
    return _sinDatos('Ojiva', valores.length);
  }

  final tabla = construirIntervalosDeClase(valores);
  final etiquetas = <String>[formatearCorto(tabla.intervalos.first.limiteInferior)];
  final alturas = <double>[0];
  var acumulada = 0;

  for (final intervalo in tabla.intervalos) {
    acumulada += intervalo.frecuencia;
    etiquetas.add(formatearCorto(intervalo.limiteSuperior));
    alturas.add(acumulada / tabla.n * 100);
  }

  return Resultado(
    titulo: 'Ojiva de $nombre',
    tablas: [],
    interpretacion: 'La curva sube desde 0 % hasta 100 %. Cada punto indica qué porcentaje '
        'de los casos tiene $nombre menor que ese límite superior.',
    grafica: DatosGrafica(
      tipo: TipoGrafica.lineas,
      titulo: 'Ojiva (Hi %) de $nombre',
      tituloEjeX: '$nombre (límite superior)',
      tituloEjeY: 'Porcentaje acumulado (Hi %)',
      etiquetas: etiquetas,
      alturas: alturas,
    ),
  );
}

Resultado _sinDatos(String titulo, int cantidad) {
  return Resultado(
    titulo: titulo,
    tablas: [],
    advertencias: ['Se necesitan al menos 5 valores numéricos (hay $cantidad).'],
  );
}
