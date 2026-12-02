// Pruebas de los cálculos de las gráficas. Valores esperados calculados con scipy.

import 'package:backend/backend.dart';
import 'package:backend/distribuciones/distribuciones.dart';
import 'package:backend/graficas/agrupar.dart';
import 'package:backend/graficas/graficas_relacion.dart';
import 'package:test/test.dart';

Dataset datasetDeUnaColumna(List<String> valores) {
  final datos = Dataset();
  datos.agregarVariable(Variable(nombre: 'x'));
  for (var i = 0; i < valores.length; i++) {
    datos.escribirCelda(i, 0, valores[i]);
  }
  return datos;
}

void main() {
  final conAtipico = ['2', '4', '4', '4', '5', '5', '7', '9', '30'];

  test('cuantil normal: 0.975 -> 1.96', () {
    expect(cuantilNormal(0.975), closeTo(1.959963984540054, 1e-6));
  });

  test('diagrama de caja: cuartiles, bigotes y atípico', () {
    final resultado = generarGrafica('caja', datasetDeUnaColumna(conAtipico), [0, sinVariable]);
    final caja = resultado.grafica!.cajas.first;

    expect(caja.q1, 4);
    expect(caja.mediana, 5);
    expect(caja.q3, 8);
    expect(caja.bigoteInferior, 2);
    expect(caja.bigoteSuperior, 9); // el 30 queda fuera
    expect(caja.atipicos, [30]);
  });

  test('Q-Q normal con la fórmula de Blom', () {
    final resultado = generarGrafica('qq', datasetDeUnaColumna(conAtipico), [0]);
    final esperados = resultado.grafica!.valoresY;

    expect(esperados.first, closeTo(-5.027090076639841, 1e-5));
    expect(esperados.last, closeTo(20.5826456321954, 1e-5));
  });

  test('P-P normal', () {
    final resultado = generarGrafica('pp', datasetDeUnaColumna(conAtipico), [0]);
    final grafica = resultado.grafica!;

    expect(grafica.valoresX.first, closeTo(0.06756756756756757, 1e-9));
    expect(grafica.valoresY.first, closeTo(0.2500957306437672, 1e-6));
    expect(grafica.valoresY.last, closeTo(0.9952433152173604, 1e-6));
  });

  test('recta de regresión y R² iguales que scipy', () {
    final x = <double>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
    final y = <double>[2, 4, 5, 4, 5, 7, 8, 9, 10, 12];
    final recta = calcularRectaDeRegresion(x, y);

    expect(recta.pendiente, closeTo(1.006060606060606, 1e-9));
    expect(recta.intercepto, closeTo(1.0666666666666664, 1e-9));
    expect(calcularR2(x, y, recta), closeTo(0.9446044151926507, 1e-9));
  });

  test('barras agrupadas cuentan cada combinación', () {
    final datos = importarCsv('carrera,sexo\nA,1\nA,2\nA,1\nB,2\n').datos;
    final resultado = generarGrafica('barras_agrupadas', datos, [0, 1]);
    final series = resultado.grafica!.series;

    expect(series.length, 2);
    expect(series[0].valores, [2, 0]); // sexo 1: A=2, B=0
    expect(series[1].valores, [1, 1]); // sexo 2: A=1, B=1
  });

  test('todas las gráficas del catálogo se generan sin errores', () {
    final datos = importarCsv(
      'nota,horas,turno\n15,9,1\n12,8,2\n17,12,1\n14,8.4,2\n11,7.6,1\n18,12.8,2\n13,9,1\n',
    ).datos;

    for (final definicion in catalogoDeGraficas) {
      // Numéricas: nota (0) y horas (1). Las demás: turno (2).
      final columnas = <int>[];
      var siguienteNumerica = 0;
      for (final entrada in definicion.entradas) {
        if (entrada.soloNumericas) {
          columnas.add(siguienteNumerica);
          siguienteNumerica++;
        } else {
          columnas.add(2);
        }
      }
      final resultado = generarGrafica(definicion.id, datos, columnas);
      expect(resultado.grafica, isNotNull, reason: definicion.id);
    }
  });

  test('los ciclos en números romanos se ordenan por su valor', () {
    expect(categoriasOrdenadas(['IX', 'I', 'V', 'III', 'VII', 'X', 'IV']), ['I', 'III', 'IV', 'V', 'VII', 'IX', 'X']);
    expect(valorDeNumeroRomano('VIII'), 8);
    expect(valorDeNumeroRomano('Mañana'), isNull);
    // "C" es un lenguaje, no el 100 romano: con categorías mixtas, orden alfabético.
    expect(categoriasOrdenadas(['Java', 'C', 'C++']), ['C', 'C++', 'Java']);
  });

  group('Gráficas 3D', () {
    final datos = Dataset();
    datos.agregarVariable(Variable(nombre: 'ciclo', tipo: TipoVariable.texto));
    datos.agregarVariable(Variable(nombre: 'sexo', tipo: TipoVariable.texto));
    datos.agregarVariable(Variable(nombre: 'horas'));
    datos.agregarVariable(Variable(nombre: 'nota'));
    datos.agregarVariable(Variable(nombre: 'edad'));
    datos.filas.addAll([
      ['III', 'F', '10', '14', '19'],
      ['I', 'M', '5', '11', ''],
      ['III', 'M', '12', '15', '20'],
      ['I', 'F', '8', '13', '18'],
      ['III', 'F', '6', '12', '21'],
    ]);

    test('barras 3D: mismos recuentos que la tabla cruzada', () {
      final grafica = generarGrafica('barras_3d', datos, [0, 1]).grafica!;
      expect(grafica.tipo, TipoGrafica.barras3d);
      expect(grafica.etiquetas, ['I', 'III']);
      expect(grafica.series.map((serie) => serie.nombre), ['F', 'M']);
      expect(grafica.series[0].valores, [1, 2]); // F en I y en III
      expect(grafica.tituloEjeZ, 'sexo');
    });

    test('dispersión 3D: solo filas con las tres variables', () {
      final resultado = generarGrafica('dispersion_3d', datos, [2, 3, 4]);
      final grafica = resultado.grafica!;
      expect(grafica.valoresX, [10, 12, 8, 6]); // la fila sin edad se salta
      expect(grafica.valoresZ, [19, 20, 18, 21]);
      expect(resultado.tablas[0].titulo, contains('N = 4'));
    });
  });
}
