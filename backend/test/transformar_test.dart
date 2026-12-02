// Calcular variable (fórmulas) y agrupar en rangos.

import 'dart:io';

import 'package:backend/backend.dart';
import 'package:test/test.dart';

Dataset notas() {
  final datos = Dataset();
  datos.agregarVariable(Variable(nombre: 'p1'));
  datos.agregarVariable(Variable(nombre: 'p2'));
  datos.agregarVariable(Variable(nombre: 'Peso'));
  datos.filas.addAll([
    ['12', '15', '64'],
    ['8', '', '81'],
    ['14,5', '16', '0'],
  ]);
  return datos;
}

void main() {
  group('Calcular variable', () {
    test('promedio con paréntesis y coma decimal', () {
      final columna = calcularColumna(notas(), '(p1 + p2) / 2');
      expect(columna.valores, ['13.5', '', '15.25']);
      expect(columna.filasVacias, 1);
    });

    test('prioridad de operadores, potencia y negativo', () {
      final datos = notas();
      expect(calcularColumna(datos, '2 + p1 * 3').valores.first, '38');
      expect(calcularColumna(datos, '2 ^ 3 ^ 2').valores.first, '512');
      expect(calcularColumna(datos, '-p1 + 1').valores.first, '-11');
      expect(calcularColumna(datos, '-2 ^ 2').valores.first, '4');
    });

    test('funciones y nombres sin importar mayúsculas', () {
      final datos = notas();
      expect(calcularColumna(datos, 'RAIZ(peso)').valores, ['8', '9', '0']);
      expect(calcularColumna(datos, 'redondear(p1 / 3)').valores.first, '4');
      expect(calcularColumna(datos, 'log(100)').valores.first, '2');
    });

    test('dividir entre 0 o ln(0) deja la celda vacía', () {
      final datos = notas();
      expect(calcularColumna(datos, 'p1 / peso').valores.last, '');
      expect(calcularColumna(datos, 'ln(peso)').valores.last, '');
    });

    test('errores con mensajes claros', () {
      final datos = notas();
      expect(() => calcularColumna(datos, 'p1 + nota'),
          throwsA(predicate((e) => e.toString().contains('No existe la variable "nota"'))));
      expect(() => calcularColumna(datos, '(p1 + p2'),
          throwsA(predicate((e) => e.toString().contains('Falta cerrar'))));
      expect(() => calcularColumna(datos, 'p1 +'),
          throwsA(predicate((e) => e.toString().contains('termina antes'))));
      expect(() => calcularColumna(datos, 'p1 # 2'), throwsFormatException);
      expect(() => calcularColumna(datos, 'p1 p2'),
          throwsA(predicate((e) => e.toString().contains('Sobra'))));
    });
  });

  group('Agrupar en rangos', () {
    test('rangos sugeridos con las edades del curso', () {
      final bytes = File('test/archivos/5_curso_tres_casos.xlsx').readAsBytesSync();
      final datos = importarExcel(bytes, hoja: 'caso1').datos;
      final rangos = rangosSugeridos(datos, 1);

      expect([for (final r in rangos) r.etiqueta],
          ['17 a 18', '19 a 20', '21 a 22', '23 a 24', '25 a 27']);

      final columna = agruparEnRangos(datos, 1, rangos);
      expect(columna.filasVacias, 0);
      expect(columna.etiquetasDeValor['1'], '17 a 18');
      // Mismas frecuencias que la tabla por intervalos: 22, 19, 20, 15, 24.
      expect(columna.valores.where((v) => v == '1').length, 22);
      expect(columna.valores.where((v) => v == '5').length, 24);
    });

    test('valores fuera de los rangos quedan vacíos', () {
      final columna = agruparEnRangos(notas(), 0, [Rango(0, 10, 'Desaprobado'), Rango(11, 13, 'Regular')]);
      expect(columna.valores, ['2', '1', '']);
    });
  });
}
