// Pruebas con los datos reales del curso de Estadística Descriptiva
// (archivo "Datos.xlsx": caso 1 edades, caso 2 tiempos de espera,
// caso 3 usuarios diarios). Los valores esperados salen de numpy/scipy.

import 'dart:io';

import 'package:backend/backend.dart';
import 'package:test/test.dart';

/// Busca el valor de la fila cuya primera celda es [medida].
String valorDe(TablaResultado tabla, String medida) {
  for (final fila in tabla.filas) {
    if (fila[0] == medida) {
      return fila[1];
    }
  }
  throw StateError('No está la medida "$medida"');
}

void main() {
  final bytes = File('test/archivos/5_curso_tres_casos.xlsx').readAsBytesSync();

  group('Excel con varias hojas', () {
    test('lista las tres hojas con datos', () {
      expect(hojasConDatos(bytes), ['caso1', 'caso2', 'caso3']);
    });

    test('importa la hoja elegida saltando la fila de título', () {
      final caso2 = importarExcel(bytes, hoja: 'caso2').datos;
      expect(caso2.cantidadDeFilas, 100);
      expect(caso2.variables[1].nombreVisible, 'establecimiento');
      expect(caso2.variables[2].tipo, TipoVariable.numerica);
    });

    test('una hoja que no existe da un error claro', () {
      expect(() => importarExcel(bytes, hoja: 'caso9'), throwsFormatException);
    });
  });

  group('Caso 1: edades', () {
    final datos = importarExcel(bytes, hoja: 'caso1').datos;

    test('tabla por intervalos: Sturges, ajuste de k y fi', () {
      final resultado = ejecutarAnalisis('tabla_intervalos', datos, [1]);
      final frecuencias = resultado.tablas[0];

      // k de Sturges = 8, pero con A = 2 bastan 5 intervalos (17 a 27).
      expect(frecuencias.filas.length, 6); // 5 intervalos + total
      expect(frecuencias.filas[0][1], '[17 ; 19>');
      expect(frecuencias.filas[4][1], '[25 ; 27]');

      final fi = [for (var i = 0; i < 5; i++) frecuencias.filas[i][3]];
      expect(fi, ['22', '19', '20', '15', '24']);
      expect(frecuencias.filas[4][4], '100'); // Fi final

      final medidas = resultado.tablas[1];
      expect(valorDe(medidas, 'Media (x̄)'), '22.000');
      expect(valorDe(medidas, 'Mediana (Me)'), '21.900');
      expect(valorDe(medidas, 'Moda (Mo)'), '25.545');
      expect(valorDe(medidas, 'Varianza (s²)'), '8.808');
    });

    test('percentiles y deciles iguales a numpy (método weibull = SPSS)', () {
      final resultado = ejecutarAnalisis('posicion', datos, [1]);
      final cuartiles = resultado.tablas[0];
      expect(cuartiles.filas[0][3], '19.000');
      expect(cuartiles.filas[1][3], '22.000');
      expect(cuartiles.filas[2][3], '24.000');

      final deciles = resultado.tablas[1];
      expect(deciles.filas[2][3], '19.300'); // D3
      expect(deciles.filas[8][3], '26.900'); // D9
    });

    test('descriptivos: CV, IC 95 % y media recortada iguales a scipy', () {
      final tabla = ejecutarAnalisis('descriptivos', datos, [1]).tablas[0];
      expect(valorDe(tabla, 'Coeficiente de variación'), '14.89 %');
      expect(valorDe(tabla, 'IC 95 % de la media: límite inferior'), '21.030');
      expect(valorDe(tabla, 'IC 95 % de la media: límite superior'), '22.310');
      expect(valorDe(tabla, 'Media recortada al 5 %'), '21.633');
    });
  });

  group('Caso 2: tiempos de espera', () {
    final datos = importarExcel(bytes, hoja: 'caso2').datos;

    test('tabla por intervalos sin ajuste (k = 8, A = 9)', () {
      final resultado = ejecutarAnalisis('tabla_intervalos', datos, [2]);
      final fi = [for (var i = 0; i < 8; i++) resultado.tablas[0].filas[i][3]];
      expect(fi, ['5', '16', '25', '26', '17', '9', '1', '1']);
      expect(valorDe(resultado.tablas[1], 'Mediana (Me)'), '33.385');
      expect(valorDe(resultado.tablas[1], 'Moda (Mo)'), '32.900');
    });

    test('CV por establecimiento: el Hospital Regional es el más homogéneo', () {
      final resultado = ejecutarAnalisis('descriptivos_grupo', datos, [2, 1]);
      final filas = resultado.tablas[0].filas;
      expect(filas[0][0], 'C.S. Amarilis');
      expect(filas[0][1], '41');
      expect(filas[0][6], '41.91 %');
      expect(filas[1][6], '39.39 %');
      expect(filas[2][6], '36.69 %');
      expect(resultado.interpretacion, contains('"Hospital Regional" es el grupo más homogéneo'));
    });

    test('polígono y ojiva usan los mismos intervalos', () {
      final poligono = generarGrafica('poligono', datos, [2]).grafica!;
      expect(poligono.alturas, [0, 5, 16, 25, 26, 17, 9, 1, 1, 0]);
      expect(poligono.etiquetas.first, '0.5');

      final ojiva = generarGrafica('ojiva', datos, [2]).grafica!;
      expect(ojiva.alturas.first, 0);
      expect(ojiva.alturas.last, 100);
      expect(ojiva.etiquetas[1], '14');
    });
  });

  group('Caso 3: usuarios por día', () {
    final datos = importarExcel(bytes, hoja: 'caso3').datos;

    test('regresión de usuarios sobre el día igual que scipy.linregress', () {
      final resultado = ejecutarAnalisis('regresion', datos, [0, 1]);
      final resumen = resultado.tablas[0];
      final coeficientes = resultado.tablas[2];

      expect(resumen.filas[0][1], '0.619'); // R²
      expect(coeficientes.filas[0][1], '387.274'); // a
      expect(coeficientes.filas[0][2], '10.595'); // error típico de a
      expect(coeficientes.filas[1][1], '2.300'); // b
      expect(coeficientes.filas[1][2], '0.182'); // error típico de b
      expect(coeficientes.filas[1][4], '< 0.001');
      expect(resultado.interpretacion, contains('aumenta'));
    });

    test('tabla por intervalos con datos grandes', () {
      final resultado = ejecutarAnalisis('tabla_intervalos', datos, [1]);
      expect(resultado.tablas[0].filas[0][1], '[361 ; 399>');
      expect(valorDe(resultado.tablas[1], 'Media (x̄)'), '503.120');
    });
  });
}
