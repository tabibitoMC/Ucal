// ANOVA y Chi-cuadrado comparados contra scipy.

import 'package:backend/backend.dart';
import 'package:test/test.dart';

/// Arma un dataset de dos columnas (valor, grupo) a partir de listas por grupo.
Dataset datosPorGrupo(Map<String, List<int>> grupos) {
  final datos = Dataset();
  datos.agregarVariable(Variable(nombre: 'nota'));
  datos.agregarVariable(Variable(nombre: 'grupo', nivel: NivelMedida.nominal));

  var fila = 0;
  for (final grupo in grupos.entries) {
    for (final valor in grupo.value) {
      datos.escribirCelda(fila, 0, '$valor');
      datos.escribirCelda(fila, 1, grupo.key);
      fila++;
    }
  }
  return datos;
}

void main() {
  group('ANOVA de un factor', () {
    final datos = datosPorGrupo({
      'a': [85, 90, 78, 92, 88, 76],
      'b': [72, 80, 75, 68, 79, 74, 81],
      'c': [88, 95, 91, 84, 90],
    });
    final resultado = ejecutarAnalisis('anova', datos, [0, 1]);
    final tablaAnova = resultado.tablas[1];
    final bonferroni = resultado.tablas[2];

    test('sumas de cuadrados, F y p iguales que scipy', () {
      expect(tablaAnova.filas[0][1], '620.697'); // SCE
      expect(tablaAnova.filas[1][1], '411.748'); // SCD
      expect(tablaAnova.filas[0][4], '11.306'); // F
      expect(tablaAnova.filas[0][5], '0.001'); // p = 0.00101
    });

    test('eta cuadrado y Levene', () {
      expect(tablaAnova.nota, contains('η² = 0.601'));
      expect(tablaAnova.nota, contains('F = 1.100'));
      expect(tablaAnova.nota, contains('p = 0.358'));
    });

    test('Bonferroni: p ajustados iguales que scipy × 3', () {
      expect(bonferroni.filas[0][3], '0.019'); // a vs b: 0.01874
      expect(bonferroni.filas[1][3], '0.461'); // a vs c
      expect(bonferroni.filas[2][3], '0.001'); // b vs c: 0.0011
      expect(bonferroni.filas[1][4], 'No');
    });
  });

  group('Chi-cuadrado', () {
    // Tabla [[10, 15, 5], [20, 10, 15]]: filas = sexo (1, 2), columnas = carrera (A, B, C)
    final datos = Dataset();
    datos.agregarVariable(Variable(nombre: 'sexo'));
    datos.agregarVariable(Variable(nombre: 'carrera'));
    final recuentos = {'1|A': 10, '1|B': 15, '1|C': 5, '2|A': 20, '2|B': 10, '2|C': 15};
    var fila = 0;
    for (final celda in recuentos.entries) {
      final partes = celda.key.split('|');
      for (var i = 0; i < celda.value; i++) {
        datos.escribirCelda(fila, 0, partes[0]);
        datos.escribirCelda(fila, 1, partes[1]);
        fila++;
      }
    }

    final resultado = ejecutarAnalisis('chi_cuadrado', datos, [0, 1]);
    final prueba = resultado.tablas[1];

    test('Chi², gl, p y V de Cramer iguales que scipy', () {
      expect(prueba.filas[0][1], '6.597');
      expect(prueba.filas[0][2], '2');
      expect(prueba.filas[0][3], '0.037');
      expect(prueba.filas[1][1], '0.297');
    });

    test('recuentos esperados en la tabla cruzada', () {
      final tabla = resultado.tablas[0];
      expect(tabla.filas[0][1], '10 (12.0)');
      expect(tabla.filas[1][3], '15 (12.0)');
      expect(tabla.filas.last.last, '75'); // total general
    });
  });
}
