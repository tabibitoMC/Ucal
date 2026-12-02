// Gráficas en 3D (como las de SPSS): la interfaz las dibuja y deja girarlas.
//   - Barras 3D: está en graficas_categoricas.dart (mismos recuentos que
//     "Barras agrupadas", con tipo barras3d).
//   - Dispersión 3D: un punto por caso con tres variables numéricas.

import '../estadistica/calculos_basicos.dart';
import '../estadistica/formato.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';

Resultado graficaDispersion3D(Dataset datos, int columnaX, int columnaY, int columnaZ) {
  final nombreX = datos.variables[columnaX].nombreVisible;
  final nombreY = datos.variables[columnaY].nombreVisible;
  final nombreZ = datos.variables[columnaZ].nombreVisible;
  final titulo = 'Dispersión 3D: $nombreY según $nombreX y $nombreZ';

  // Paso 1: solo las filas con los tres valores.
  final xs = <double>[];
  final ys = <double>[];
  final zs = <double>[];
  for (final fila in datos.filas) {
    final x = convertirANumero(fila[columnaX]);
    final y = convertirANumero(fila[columnaY]);
    final z = convertirANumero(fila[columnaZ]);
    if (x != null && y != null && z != null) {
      xs.add(x);
      ys.add(y);
      zs.add(z);
    }
  }

  if (xs.length < 3) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['Se necesitan al menos 3 filas con las tres variables completas (hay ${xs.length}).'],
    );
  }

  // Paso 2: un resumen de cada eje, para leer la gráfica con números.
  final filas = <List<String>>[];
  for (final eje in [(nombreX, xs), (nombreY, ys), (nombreZ, zs)]) {
    filas.add([
      eje.$1,
      formatear(calcularMedia(eje.$2)),
      formatearValor(calcularMinimo(eje.$2)),
      formatearValor(calcularMaximo(eje.$2)),
    ]);
  }

  return Resultado(
    titulo: titulo,
    tablas: [
      TablaResultado(titulo: 'Ejes de la gráfica (N = ${xs.length})', encabezados: ['Variable', 'Media', 'Mínimo', 'Máximo'], filas: filas),
    ],
    interpretacion: 'Cada punto es un caso. Arrastra la gráfica para girarla y buscar si los '
        'puntos forman una nube alargada (relación) o una bola sin forma (sin relación).',
    grafica: DatosGrafica(
      tipo: TipoGrafica.dispersion3d,
      titulo: titulo,
      tituloEjeX: nombreX,
      tituloEjeY: nombreY,
      tituloEjeZ: nombreZ,
      valoresX: xs,
      valoresY: ys,
      valoresZ: zs,
    ),
  );
}
