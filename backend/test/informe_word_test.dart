// El informe de Word: que sea un .docx válido (ZIP con XML bien formado)
// y que traiga títulos, tablas, imagen, interpretación y pasos.

import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:backend/backend.dart';
import 'package:test/test.dart';
import 'package:xml/xml.dart';

/// Un PNG de 1x1 píxel (sirve para probar que la imagen entra al documento).
final pngDePrueba = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  final bytes = File('test/archivos/5_curso_tres_casos.xlsx').readAsBytesSync();
  final datos = importarExcel(bytes, hoja: 'caso2').datos;
  final resultados = [
    ejecutarAnalisis('tabla_intervalos', datos, [2]),
    calcularBinomial(10, 0.05, const Consulta(TipoConsulta.igual, 2)),
  ];

  final docx = crearInformeWord(
    titulo: 'Informe de resultados',
    subtitulo: 'Proyecto "Caso 2" <prueba> & más',
    resultados: resultados,
    imagenes: [ImagenPng(pngDePrueba, 900, 450), null],
  );
  final zip = ZipDecoder().decodeBytes(docx);

  String leer(String nombre) => utf8.decode(zip.findFile(nombre)!.content as List<int>);

  test('tiene todas las partes de un .docx', () {
    for (final parte in [
      '[Content_Types].xml',
      '_rels/.rels',
      'word/document.xml',
      'word/styles.xml',
      'word/_rels/document.xml.rels',
      'word/media/grafica0.png',
    ]) {
      expect(zip.findFile(parte), isNotNull, reason: parte);
    }
    expect(zip.findFile('word/media/grafica1.png'), isNull); // el segundo no tiene imagen
  });

  test('todo el XML está bien formado (con caracteres especiales escapados)', () {
    for (final archivo in zip.files) {
      if (archivo.name.endsWith('.xml') || archivo.name.endsWith('.rels')) {
        expect(() => XmlDocument.parse(leer(archivo.name)), returnsNormally, reason: archivo.name);
      }
    }
  });

  test('el documento trae títulos, tablas, imagen, interpretación y pasos', () {
    final documento = leer('word/document.xml');
    expect(documento, contains('Tabla por intervalos: Espera min'));
    expect(documento, contains('[5 ; 14&gt;'));
    expect(documento, contains('r:embed="rIdGrafica0"'));
    expect(documento, contains('Interpretación'));
    expect(documento, contains('Mediana agrupada'));
    expect(documento, contains('P(X = 2) en una Binomial'));
    expect('<w:tbl>'.allMatches(documento).length, 5); // 2 + 3 tablas
  });
}
