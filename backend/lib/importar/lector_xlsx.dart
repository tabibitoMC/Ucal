// Lector de archivos Excel (.xlsx) hecho a mano.
//
// ¿Por qué no usamos una librería? La que usábamos fallaba con muchos archivos
// (los que guardan LibreOffice, Google Sheets o Python). Leer un .xlsx no es
// tan difícil, porque un .xlsx es solo un ZIP con archivos XML adentro:
//
//   xl/workbook.xml              -> lista de hojas (nombre + id)
//   xl/_rels/workbook.xml.rels   -> qué archivo corresponde a cada id
//   xl/sharedStrings.xml         -> todos los textos (las celdas guardan un número
//                                   que apunta a esta lista)
//   xl/worksheets/sheet1.xml     -> las celdas de la hoja: <c r="B3" t="s"><v>4</v></c>

import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// Una hoja ya leída: su nombre y sus celdas como texto.
/// filas[0][0] es la celda A1, filas[2][1] es la B3, etc.
class HojaExcel {
  final String nombre;
  final List<List<String>> filas;

  HojaExcel(this.nombre, this.filas);

  bool get estaVacia {
    for (final fila in filas) {
      for (final celda in fila) {
        if (celda.isNotEmpty) {
          return false;
        }
      }
    }
    return true;
  }
}

/// Lee todas las hojas de un archivo .xlsx.
List<HojaExcel> leerXlsx(List<int> bytes) {
  final zip = ZipDecoder().decodeBytes(bytes);

  final textosCompartidos = _leerTextosCompartidos(zip);
  final rutasDeHojas = _leerRutasDeHojas(zip);

  final hojas = <HojaExcel>[];
  for (final hoja in rutasDeHojas.entries) {
    final xml = _leerArchivoDelZip(zip, hoja.value);
    if (xml != null) {
      hojas.add(HojaExcel(hoja.key, _leerCeldas(xml, textosCompartidos)));
    }
  }
  return hojas;
}

// -----------------------------------------------------------------------------
// Paso 1: los textos compartidos (sharedStrings.xml)
// -----------------------------------------------------------------------------

List<String> _leerTextosCompartidos(Archive zip) {
  final xml = _leerArchivoDelZip(zip, 'xl/sharedStrings.xml');
  if (xml == null) {
    return []; // un archivo sin textos (solo números) no tiene este archivo
  }

  final textos = <String>[];
  for (final elemento in _elementosLlamados(xml.rootElement, 'si')) {
    // Un texto puede venir partido en varios <t> (por ejemplo, con negritas).
    final partes = StringBuffer();
    for (final t in _elementosLlamados(elemento, 't')) {
      partes.write(t.innerText);
    }
    textos.add(partes.toString());
  }
  return textos;
}

// -----------------------------------------------------------------------------
// Paso 2: qué hojas hay y en qué archivo está cada una
// -----------------------------------------------------------------------------

/// Devuelve {nombre de la hoja: ruta dentro del ZIP}, en el orden del libro.
Map<String, String> _leerRutasDeHojas(Archive zip) {
  final libro = _leerArchivoDelZip(zip, 'xl/workbook.xml');
  final relaciones = _leerArchivoDelZip(zip, 'xl/_rels/workbook.xml.rels');
  if (libro == null || relaciones == null) {
    throw const FormatException('No parece un archivo de Excel (.xlsx) válido.');
  }

  // id de relación -> archivo (ej: "rId1" -> "worksheets/sheet1.xml")
  final archivoPorId = <String, String>{};
  for (final relacion in _elementosLlamados(relaciones.rootElement, 'Relationship')) {
    archivoPorId[relacion.getAttribute('Id') ?? ''] = relacion.getAttribute('Target') ?? '';
  }

  final rutas = <String, String>{};
  for (final hoja in _elementosLlamados(libro.rootElement, 'sheet')) {
    final nombre = hoja.getAttribute('name') ?? 'Hoja';
    final id = _atributoSinPrefijo(hoja, 'id');
    final destino = archivoPorId[id];
    if (destino != null) {
      rutas[nombre] = _rutaCompleta(destino);
    }
  }
  return rutas;
}

/// Excel guarda rutas relativas ("worksheets/sheet1.xml") y otros programas
/// absolutas ("/xl/worksheets/sheet1.xml"). Esta diferencia es la que rompía
/// la librería anterior: aquí aceptamos las dos.
String _rutaCompleta(String destino) {
  if (destino.startsWith('/')) {
    return destino.substring(1);
  }
  return 'xl/$destino';
}

// -----------------------------------------------------------------------------
// Paso 3: las celdas de una hoja
// -----------------------------------------------------------------------------

List<List<String>> _leerCeldas(XmlDocument hoja, List<String> textosCompartidos) {
  final filas = <List<String>>[];

  for (final fila in _elementosLlamados(hoja.rootElement, 'row')) {
    for (final celda in _elementosLlamados(fila, 'c')) {
      final referencia = celda.getAttribute('r'); // ej: "B3"
      if (referencia == null) {
        continue;
      }

      final posicionFila = _filaDeReferencia(referencia);
      final posicionColumna = _columnaDeReferencia(referencia);
      final valor = _valorDeCelda(celda, textosCompartidos);

      // Agrandamos la tabla hasta que quepa esta celda.
      while (filas.length <= posicionFila) {
        filas.add([]);
      }
      final filaDestino = filas[posicionFila];
      while (filaDestino.length <= posicionColumna) {
        filaDestino.add('');
      }
      filaDestino[posicionColumna] = valor;
    }
  }
  return filas;
}

/// El texto de una celda según su tipo (atributo "t").
String _valorDeCelda(XmlElement celda, List<String> textosCompartidos) {
  final tipo = celda.getAttribute('t');
  final v = _primerElemento(celda, 'v')?.innerText ?? '';

  switch (tipo) {
    case 's': // texto compartido: v es la posición en la lista
      final posicion = int.tryParse(v);
      if (posicion == null || posicion >= textosCompartidos.length) {
        return '';
      }
      return textosCompartidos[posicion].trim();

    case 'inlineStr': // texto escrito dentro de la misma celda
      final partes = StringBuffer();
      for (final t in _elementosLlamados(celda, 't')) {
        partes.write(t.innerText);
      }
      return partes.toString().trim();

    case 'str': // resultado de una fórmula que da texto
    case 'e': // error (#DIV/0!, etc.)
      return v.trim();

    case 'b': // verdadero/falso
      return v == '1' ? 'VERDADERO' : 'FALSO';

    default: // número
      return _numeroLimpio(v);
  }
}

/// Excel guarda 0.1 + 0.2 como "0.30000000000000004". Lo dejamos como "0.3".
String _numeroLimpio(String texto) {
  final numero = double.tryParse(texto);
  if (numero == null) {
    return texto.trim();
  }
  if (numero == numero.roundToDouble() && numero.abs() < 1e15) {
    return numero.toInt().toString();
  }
  return double.parse(numero.toStringAsPrecision(12)).toString();
}

/// "B3" -> fila 2 (contando desde 0).
int _filaDeReferencia(String referencia) {
  final numeros = referencia.replaceAll(RegExp(r'[A-Za-z]'), '');
  return int.parse(numeros) - 1;
}

/// "B3" -> columna 1 (contando desde 0). "AA7" -> columna 26.
int _columnaDeReferencia(String referencia) {
  final letras = referencia.replaceAll(RegExp(r'[0-9]'), '').toUpperCase();

  var columna = 0;
  for (final letra in letras.codeUnits) {
    columna = columna * 26 + (letra - 'A'.codeUnitAt(0) + 1);
  }
  return columna - 1;
}

/// Columna 0 -> "A", 1 -> "B", 26 -> "AA". Lo contrario de la función de arriba.
String letraDeColumna(int columna) {
  var numero = columna + 1;
  var letras = '';

  while (numero > 0) {
    final resto = (numero - 1) % 26;
    letras = String.fromCharCode('A'.codeUnitAt(0) + resto) + letras;
    numero = (numero - 1) ~/ 26;
  }
  return letras;
}

// -----------------------------------------------------------------------------
// Ayudas para leer el ZIP y el XML
// -----------------------------------------------------------------------------

XmlDocument? _leerArchivoDelZip(Archive zip, String ruta) {
  final archivo = zip.findFile(ruta);
  if (archivo == null) {
    return null;
  }
  archivo.decompress();
  final texto = utf8.decode(archivo.content as List<int>);
  return XmlDocument.parse(texto);
}

/// Busca elementos por su nombre sin importar el prefijo (algunos programas
/// escriben `<x:row>` en vez de `<row>`).
Iterable<XmlElement> _elementosLlamados(XmlElement padre, String nombre) {
  return padre.descendantElements.where((elemento) => elemento.name.local == nombre);
}

XmlElement? _primerElemento(XmlElement padre, String nombre) {
  for (final elemento in padre.childElements) {
    if (elemento.name.local == nombre) {
      return elemento;
    }
  }
  return null;
}

/// Lee un atributo como "r:id" sin importar qué prefijo use el archivo.
String _atributoSinPrefijo(XmlElement elemento, String nombre) {
  for (final atributo in elemento.attributes) {
    if (atributo.name.local == nombre) {
      return atributo.value;
    }
  }
  return '';
}
