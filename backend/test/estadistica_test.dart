// Pruebas de los análisis. Valores esperados calculados con scipy.

import 'package:backend/backend.dart';
import 'package:backend/estadistica/calculos_basicos.dart';
import 'package:test/test.dart';

/// Crea un dataset de una columna numérica.
Dataset datasetDeUnaColumna(List<String> valores) {
  final datos = Dataset();
  datos.agregarVariable(Variable(nombre: 'x'));
  for (var i = 0; i < valores.length; i++) {
    datos.escribirCelda(i, 0, valores[i]);
  }
  return datos;
}

void main() {
  group('Cálculos básicos', () {
    final valores = <double>[2, 4, 4, 4, 5, 5, 7, 9];

    test('media, mediana y moda', () {
      expect(calcularMedia(valores), 5);
      expect(calcularMediana(valores), 4.5);
      expect(calcularModas(valores), [4]);
    });

    test('varianza y desviación muestral', () {
      expect(calcularVarianza(valores), closeTo(32 / 7, 1e-12));
    });

    test('cuartiles con el método de SPSS', () {
      expect(calcularPercentil(valores, 25), 4);
      expect(calcularPercentil(valores, 75), 6.5);
    });

    test('asimetría y curtosis como SPSS', () {
      expect(calcularAsimetria(valores), closeTo(0.8184875533567996, 1e-9));
      expect(calcularCurtosis(valores), closeTo(0.9406249999999998, 1e-9));
    });
  });

  group('Dataset', () {
    test('acepta coma decimal y salta celdas vacías o con texto', () {
      final datos = datasetDeUnaColumna(['12,5', '', 'abc', '3']);
      expect(datos.columnaComoNumeros(0), [12.5, 3]);
    });
  });

  group('Prueba t independiente', () {
    final grupoA = [85, 90, 78, 92, 88, 76, 95, 89, 84, 91];
    final grupoB = [72, 80, 75, 68, 79, 74, 81, 70, 77, 73, 69];

    final datos = Dataset();
    datos.agregarVariable(Variable(nombre: 'nota'));
    datos.agregarVariable(Variable(nombre: 'grupo'));
    var fila = 0;
    for (final nota in grupoA) {
      datos.escribirCelda(fila, 0, '$nota');
      datos.escribirCelda(fila, 1, '1');
      fila++;
    }
    for (final nota in grupoB) {
      datos.escribirCelda(fila, 0, '$nota');
      datos.escribirCelda(fila, 1, '2');
      fila++;
    }

    final resultado = ejecutarAnalisis('prueba_t', datos, [0, 1]);
    final filaIguales = resultado.tablas[1].filas[0];
    final filaWelch = resultado.tablas[1].filas[1];

    test('Levene igual que scipy (center=mean)', () {
      expect(filaIguales[1], '0.899'); // F = 0.8985
      expect(filaIguales[2], '0.355'); // p = 0.3551
    });

    test('t de Student igual que scipy', () {
      expect(filaIguales[3], '5.368');
      expect(filaIguales[5], '< 0.001');
    });

    test('t de Welch igual que scipy', () {
      expect(filaWelch[3], '5.289');
      expect(filaWelch[4], '16.449');
    });
  });

  group('Correlación de Pearson', () {
    test('r igual que scipy', () {
      final datos = Dataset();
      datos.agregarVariable(Variable(nombre: 'x'));
      datos.agregarVariable(Variable(nombre: 'y'));
      final x = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
      final y = [2, 4, 5, 4, 5, 7, 8, 9, 10, 12];
      for (var i = 0; i < x.length; i++) {
        datos.escribirCelda(i, 0, '${x[i]}');
        datos.escribirCelda(i, 1, '${y[i]}');
      }

      final resultado = ejecutarAnalisis('correlacion', datos, [0, 1]);
      expect(resultado.tablas[0].filas[0][1], '0.972'); // r = 0.9719
    });
  });

  group('Importar CSV', () {
    test('lee separador punto y coma con coma decimal', () {
      final datos = importarCsv('edad;nota;sexo\n20;15,5;1\n22;12;2\n19;17;1\n').datos;
      expect(datos.cantidadDeVariables, 3);
      expect(datos.cantidadDeFilas, 3);
      expect(datos.columnaComoNumeros(1), [15.5, 12, 17]);
      expect(datos.variables[0].tipo, TipoVariable.numerica);
    });

    test('códigos 1/2 son nominales, pero una edad es escala', () {
      final datos = importarCsv('sexo,edad\n1,18\n2,19\n1,18\n2,20\n1,19\n2,18\n').datos;
      expect(datos.variables[0].nivel, NivelMedida.nominal);
      expect(datos.variables[1].nivel, NivelMedida.escala);
    });

    test('una columna de texto se detecta como nominal', () {
      final datos = importarCsv('nombre,edad\nAna,20\nLuis,21\n').datos;
      expect(datos.variables[0].tipo, TipoVariable.texto);
      expect(datos.variables[0].nivel, NivelMedida.nominal);
    });
  });

  group('Herramientas de Gemini', () {
    test('crear variables y escribir una fila', () {
      final datos = Dataset();
      aplicarAccion(datos, accionDesdeLlamada(LlamadaFuncion('crear_variable', {
        'nombre': 'edad',
        'tipo': 'numerica',
        'nivel': 'escala',
      })));
      aplicarAccion(datos, accionDesdeLlamada(LlamadaFuncion('crear_variable', {
        'nombre': 'sexo',
        'tipo': 'numerica',
        'nivel': 'nominal',
      })));

      final resultado = aplicarAccion(datos, accionDesdeLlamada(LlamadaFuncion('escribir_fila', {
        'fila': 3,
        'valores': ['21', '2'],
      })));

      expect(resultado, 'ok');
      expect(datos.cantidadDeFilas, 3);
      expect(datos.leerCelda(2, 0), '21');
    });

    test('avisa a Gemini si manda menos valores que variables', () {
      final datos = Dataset();
      datos.agregarVariable(Variable(nombre: 'a'));
      datos.agregarVariable(Variable(nombre: 'b'));

      final resultado = aplicarAccion(datos, AccionEscribirFila(0, ['1']));
      expect(resultado, startsWith('error'));
    });
  });
}
