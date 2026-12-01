// Pruebas de guardar/abrir proyectos y exportar.

import 'package:backend/backend.dart';
import 'package:test/test.dart';

void main() {
  Dataset ejemplo() {
    final datos = Dataset();
    datos.agregarVariable(Variable(nombre: 'nota', etiqueta: 'Nota final'));
    datos.agregarVariable(Variable(
      nombre: 'sexo',
      nivel: NivelMedida.nominal,
      etiquetasDeValor: {'1': 'Hombre', '2': 'Mujer'},
    ));
    datos.escribirCelda(0, 0, '15,5');
    datos.escribirCelda(0, 1, '1');
    datos.escribirCelda(1, 0, '12');
    datos.escribirCelda(1, 1, '2');
    return datos;
  }

  test('guardar y volver a abrir deja todo igual', () {
    final original = ejemplo();
    final abierto = proyectoDesdeJson(proyectoComoJson(original, 'prueba'));

    expect(abierto.cantidadDeVariables, 2);
    expect(abierto.filas, original.filas);
    expect(abierto.variables[0].etiqueta, 'Nota final');
    expect(abierto.variables[1].nivel, NivelMedida.nominal);
    expect(abierto.variables[1].etiquetasDeValor, {'1': 'Hombre', '2': 'Mujer'});
  });

  test('un archivo que no es .ucal da un error claro', () {
    expect(() => proyectoDesdeJson('hola'), throwsFormatException);
    expect(() => proyectoDesdeJson('{"otra": 1}'), throwsFormatException);
  });

  test('exportar CSV con punto y coma, y con etiquetas', () {
    final datos = ejemplo();
    expect(datasetComoCsv(datos).trim(), 'nota;sexo\r\n15,5;1\r\n12;2');
    expect(datasetComoCsv(datos, usarEtiquetas: true), contains('15,5;Hombre'));
  });

  test('un CSV exportado se puede volver a importar', () {
    final reimportado = importarCsv(datasetComoCsv(ejemplo())).datos;
    expect(reimportado.columnaComoNumeros(0), [15.5, 12]);
  });

  test('resultado como texto para pegar en Excel', () {
    final resultado = ejecutarAnalisis('frecuencias', ejemplo(), [1]);
    final texto = resultadoComoTextoParaPegar(resultado);
    expect(texto, contains('Valor\tFrecuencia'));
    expect(texto, contains('Hombre\t1'));
  });
}
