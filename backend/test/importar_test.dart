// Pruebas de importación con archivos "reales": títulos arriba, columnas
// vacías, tablas que no empiezan en A1 y archivos sin encabezados.
// Los .xlsx de test/archivos/ los generó Python (openpyxl), que es justo el
// tipo de archivo con el que fallaba la librería anterior.

import 'dart:io';

import 'package:backend/backend.dart';
import 'package:test/test.dart';

List<String> nombres(Dataset datos) {
  return [for (final variable in datos.variables) variable.nombre];
}

ResultadoImportacion abrir(String archivo) {
  return importarExcel(File('test/archivos/$archivo').readAsBytesSync());
}

void main() {
  group('Excel', () {
    test('salta el título y las notas de arriba', () {
      final resultado = abrir('1_titulo_arriba.xlsx');

      expect(nombres(resultado.datos), ['alumno', 'sexo', 'edad', 'parcial', 'final']);
      expect(resultado.datos.cantidadDeFilas, 12);
      // El encabezado original se guarda como etiqueta, para mostrarlo tal cual.
      expect(resultado.datos.variables[0].etiqueta, 'Alumno');
      expect(resultado.datos.variables[0].nombreVisible, 'Alumno');
      expect(resultado.avisos.first, contains('Registro de notas'));
    });

    test('tabla que empieza en B3 y columnas vacías con formato', () {
      final resultado = abrir('2_desplazada.xlsx');

      expect(nombres(resultado.datos), ['nota', 'horas', 'turno']);
      expect(resultado.datos.cantidadDeFilas, 10);
      expect(resultado.datos.variables[1].tipo, TipoVariable.numerica);
    });

    test('sin encabezados: nombra por letra y avisa', () {
      final resultado = abrir('3_sin_encabezados.xlsx');

      expect(nombres(resultado.datos), ['columna_A', 'columna_B']);
      expect(resultado.datos.cantidadDeFilas, 10); // la primera fila es dato, no nombre
      expect(resultado.avisos.join(), contains('no tenía nombres'));
    });

    test('archivo normal: sin avisos', () {
      final resultado = abrir('4_normal.xlsx');

      expect(nombres(resultado.datos), ['nota', 'edad']);
      expect(resultado.avisos, isEmpty);
    });

    test('ninguna variable se llama VAR', () {
      for (final archivo in Directory('test/archivos').listSync()) {
        final resultado = importarExcel(File(archivo.path).readAsBytesSync());
        for (final nombre in nombres(resultado.datos)) {
          expect(nombre.startsWith('VAR'), isFalse, reason: archivo.path);
        }
      }
    });
  });

  group('CSV', () {
    test('título arriba, punto y coma y columnas vacías al final', () {
      const texto = 'Encuesta de satisfacción 2026;;;;\n'
          ';;;;\n'
          'Edad;Nota final;Turno;;\n'
          '20;15,5;M;;\n'
          '22;12;N;;\n';
      final resultado = importarCsv(texto);

      expect(nombres(resultado.datos), ['edad', 'nota_final', 'turno']);
      expect(resultado.datos.columnaComoNumeros(1), [15.5, 12]);
      expect(resultado.datos.variables[1].etiqueta, 'Nota final');
    });

    test('nombres repetidos se numeran', () {
      final resultado = importarCsv('nota,nota,edad\n1,2,3\n4,5,6\n');
      expect(nombres(resultado.datos), ['nota', 'nota_2', 'edad']);
    });
  });

  test('nombre de variable válido', () {
    expect(nombreDeVariableValido('Nota final (0-20)'), 'nota_final_0_20');
    expect(nombreDeVariableValido('  Edad  '), 'edad');
    expect(nombreDeVariableValido('¿Satisfacción?'), 'satisfacción');
    expect(nombreDeVariableValido('***'), '');
  });
}
