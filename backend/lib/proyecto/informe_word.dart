// Exporta los resultados a un documento de Word (.docx) para entregar tareas:
// título, y por cada resultado sus tablas, gráfica, interpretación y la
// solución paso a paso.
//
// Un .docx es un ZIP con archivos XML adentro. Los mínimos son:
//   [Content_Types].xml           qué tipo de archivo es cada parte
//   _rels/.rels                   dónde está el documento principal
//   word/document.xml             el texto, las tablas y las imágenes
//   word/styles.xml               los estilos (Título, Título 1, tabla…)
//   word/_rels/document.xml.rels  de qué archivo sale cada imagen
//   word/media/graficaN.png       las gráficas

import 'dart:convert';

import 'package:archive/archive.dart';

import '../modelos/resultado.dart';

/// Una gráfica ya convertida en imagen PNG (la interfaz la dibuja).
class ImagenPng {
  final List<int> bytes;
  final int ancho; // en píxeles
  final int alto;

  ImagenPng(this.bytes, this.ancho, this.alto);
}

/// Arma el .docx. [imagenes] va en paralelo a [resultados]: la imagen de la
/// gráfica de cada uno, o null si no tiene.
List<int> crearInformeWord({
  required String titulo,
  required String subtitulo,
  required List<Resultado> resultados,
  required List<ImagenPng?> imagenes,
}) {
  final cuerpo = StringBuffer();
  final relaciones = <String>[];

  cuerpo.write(_parrafo(titulo, estilo: 'Title'));
  cuerpo.write(_parrafo(subtitulo, estilo: 'Subtitle'));

  for (var i = 0; i < resultados.length; i++) {
    final imagen = imagenes[i];
    String? idImagen;
    if (imagen != null) {
      idImagen = 'rIdGrafica$i';
      relaciones.add(idImagen);
    }
    cuerpo.write(_resultado(resultados[i], imagen, idImagen, i));
  }

  final archivo = Archive();
  _agregar(archivo, '[Content_Types].xml', _tiposDeContenido);
  _agregar(archivo, '_rels/.rels', _relacionesRaiz);
  _agregar(archivo, 'word/styles.xml', _estilos);
  _agregar(archivo, 'word/document.xml', _documento(cuerpo.toString()));
  _agregar(archivo, 'word/_rels/document.xml.rels', _relacionesDelDocumento(relaciones));

  for (var i = 0; i < imagenes.length; i++) {
    final imagen = imagenes[i];
    if (imagen != null) {
      archivo.addFile(ArchiveFile('word/media/grafica$i.png', imagen.bytes.length, imagen.bytes));
    }
  }
  return ZipEncoder().encode(archivo)!;
}

void _agregar(Archive archivo, String nombre, String texto) {
  final bytes = utf8.encode(texto);
  archivo.addFile(ArchiveFile(nombre, bytes.length, bytes));
}

// ---------------------------------------------------------------------------
// Contenido de cada resultado
// ---------------------------------------------------------------------------

String _resultado(Resultado resultado, ImagenPng? imagen, String? idImagen, int numero) {
  final texto = StringBuffer();
  texto.write(_parrafo(resultado.titulo, estilo: 'Heading1'));

  for (final aviso in resultado.advertencias) {
    texto.write(_parrafo('Aviso: $aviso', cursiva: true));
  }

  for (final tabla in resultado.tablas) {
    texto.write(_parrafo(tabla.titulo, estilo: 'Heading2'));
    texto.write(_tabla(tabla));
  }

  if (imagen != null && idImagen != null) {
    texto.write(_imagen(imagen, idImagen, numero));
  }

  if (resultado.interpretacion.isNotEmpty) {
    texto.write(_parrafo('Interpretación', estilo: 'Heading2'));
    texto.write(_parrafo(resultado.interpretacion));
  }

  if (resultado.pasos.isNotEmpty) {
    texto.write(_parrafo('Solución paso a paso', estilo: 'Heading2'));
    for (var i = 0; i < resultado.pasos.length; i++) {
      texto.write(_paso(resultado.pasos[i], i + 1));
    }
  }
  return texto.toString();
}

/// Un paso: "1. Título", la fórmula, la sustitución con el resultado y,
/// si hay, la explicación en cursiva.
String _paso(PasoSolucion paso, int numero) {
  final texto = StringBuffer();
  texto.write(_parrafo('$numero. ${paso.titulo}', negrita: true));
  texto.write(_parrafo(paso.formula, sangria: true));

  var cuenta = paso.sustitucion;
  if (paso.valor.isNotEmpty) {
    cuenta = cuenta.isEmpty ? '= ${paso.valor}' : '$cuenta  →  ${paso.valor}';
  }
  if (cuenta.isNotEmpty) {
    texto.write(_parrafo(cuenta, sangria: true));
  }
  if (paso.explicacion.isNotEmpty) {
    texto.write(_parrafo(paso.explicacion, sangria: true, cursiva: true));
  }
  return texto.toString();
}

// ---------------------------------------------------------------------------
// Piezas de WordprocessingML (el XML de Word)
// ---------------------------------------------------------------------------

String _escapar(String texto) {
  return texto
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}

/// Un trozo de texto con formato (w:r = "run" en Word).
String _trozo(String texto, {bool negrita = false, bool cursiva = false}) {
  final formato = StringBuffer();
  if (negrita) {
    formato.write('<w:b/>');
  }
  if (cursiva) {
    formato.write('<w:i/>');
  }
  final propiedades = formato.isEmpty ? '' : '<w:rPr>$formato</w:rPr>';
  return '<w:r>$propiedades<w:t xml:space="preserve">${_escapar(texto)}</w:t></w:r>';
}

String _parrafo(
  String texto, {
  String? estilo,
  bool negrita = false,
  bool cursiva = false,
  bool sangria = false,
}) {
  final propiedades = StringBuffer();
  if (estilo != null) {
    propiedades.write('<w:pStyle w:val="$estilo"/>');
  }
  if (sangria) {
    propiedades.write('<w:ind w:left="360"/>');
  }
  final pPr = propiedades.isEmpty ? '' : '<w:pPr>$propiedades</w:pPr>';
  return '<w:p>$pPr${_trozo(texto, negrita: negrita, cursiva: cursiva)}</w:p>';
}

String _tabla(TablaResultado tabla) {
  final texto = StringBuffer();
  texto.write('<w:tbl><w:tblPr><w:tblStyle w:val="TablaUcal"/><w:tblW w:w="0" w:type="auto"/>'
      '<w:tblLook w:val="0420" w:firstRow="1" w:lastRow="0" w:firstColumn="0" '
      'w:lastColumn="0" w:noHBand="0" w:noVBand="1"/></w:tblPr>');

  // Fila de encabezados: se repite si la tabla pasa a otra página.
  texto.write('<w:tr><w:trPr><w:tblHeader/></w:trPr>');
  for (final encabezado in tabla.encabezados) {
    texto.write(_celda(encabezado, encabezado: true));
  }
  texto.write('</w:tr>');

  for (final fila in tabla.filas) {
    texto.write('<w:tr>');
    for (final celda in fila) {
      texto.write(_celda(celda));
    }
    texto.write('</w:tr>');
  }
  texto.write('</w:tbl>');
  // Word exige un párrafo después de una tabla; además deja un espacio.
  texto.write('<w:p/>');
  return texto.toString();
}

String _celda(String texto, {bool encabezado = false}) {
  final sombra = encabezado ? '<w:shd w:val="clear" w:color="auto" w:fill="E3E8E0"/>' : '';
  return '<w:tc><w:tcPr>$sombra</w:tcPr>'
      '<w:p><w:pPr><w:spacing w:before="40" w:after="40"/></w:pPr>${_trozo(texto, negrita: encabezado)}</w:p></w:tc>';
}

/// Imagen dentro del texto. Word mide en EMU: 1 píxel (a 96 ppp) = 9525 EMU.
/// Se ajusta para que no pase de 16 cm de ancho.
String _imagen(ImagenPng imagen, String id, int numero) {
  const emuPorPixel = 9525;
  const anchoMaximo = 5760000; // 16 cm

  var ancho = imagen.ancho * emuPorPixel;
  var alto = imagen.alto * emuPorPixel;
  if (ancho > anchoMaximo) {
    alto = alto * anchoMaximo ~/ ancho;
    ancho = anchoMaximo;
  }

  return '<w:p><w:r><w:drawing>'
      '<wp:inline distT="0" distB="0" distL="0" distR="0">'
      '<wp:extent cx="$ancho" cy="$alto"/>'
      '<wp:docPr id="${numero + 1}" name="Gráfica ${numero + 1}"/>'
      '<a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">'
      '<a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
      '<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">'
      '<pic:nvPicPr><pic:cNvPr id="${numero + 1}" name="grafica$numero.png"/><pic:cNvPicPr/></pic:nvPicPr>'
      '<pic:blipFill><a:blip r:embed="$id"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
      '<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$ancho" cy="$alto"/></a:xfrm>'
      '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>'
      '</pic:pic></a:graphicData></a:graphic></wp:inline>'
      '</w:drawing></w:r></w:p>';
}

// ---------------------------------------------------------------------------
// Archivos fijos del .docx
// ---------------------------------------------------------------------------

String _documento(String cuerpo) {
  return '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
      'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing">'
      '<w:body>$cuerpo'
      // Hoja A4 con márgenes de 2.5 cm.
      '<w:sectPr><w:pgSz w:w="11906" w:h="16838"/>'
      '<w:pgMar w:top="1418" w:right="1418" w:bottom="1418" w:left="1418" w:header="709" w:footer="709" w:gutter="0"/>'
      '</w:sectPr></w:body></w:document>';
}

String _relacionesDelDocumento(List<String> idsDeImagenes) {
  final texto = StringBuffer(
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    '<Relationship Id="rIdEstilos" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>',
  );
  for (final id in idsDeImagenes) {
    final numero = id.replaceFirst('rIdGrafica', '');
    texto.write('<Relationship Id="$id" '
        'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" '
        'Target="media/grafica$numero.png"/>');
  }
  texto.write('</Relationships>');
  return texto.toString();
}

const _tiposDeContenido = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
    '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
    '<Default Extension="xml" ContentType="application/xml"/>'
    '<Default Extension="png" ContentType="image/png"/>'
    '<Override PartName="/word/document.xml" '
    'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
    '<Override PartName="/word/styles.xml" '
    'ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/>'
    '</Types>';

const _relacionesRaiz = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    '<Relationship Id="rId1" '
    'Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" '
    'Target="word/document.xml"/>'
    '</Relationships>';

/// Estilos: letra Arial 11, títulos en el azul tinta de Ucal y una tabla con
/// bordes finos (como las tablas de SPSS en un informe).
const _estilos = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
    '<w:docDefaults><w:rPrDefault><w:rPr>'
    '<w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:eastAsia="Arial" w:cs="Arial"/>'
    '<w:sz w:val="22"/><w:szCs w:val="22"/><w:lang w:val="es-PE"/>'
    '</w:rPr></w:rPrDefault>'
    '<w:pPrDefault><w:pPr><w:spacing w:after="120" w:line="276" w:lineRule="auto"/></w:pPr></w:pPrDefault>'
    '</w:docDefaults>'
    '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/></w:style>'
    '<w:style w:type="paragraph" w:styleId="Title"><w:name w:val="Title"/><w:basedOn w:val="Normal"/>'
    '<w:pPr><w:spacing w:after="60"/></w:pPr>'
    '<w:rPr><w:b/><w:color w:val="1D2B53"/><w:sz w:val="40"/><w:szCs w:val="40"/></w:rPr></w:style>'
    '<w:style w:type="paragraph" w:styleId="Subtitle"><w:name w:val="Subtitle"/><w:basedOn w:val="Normal"/>'
    '<w:pPr><w:spacing w:after="360"/></w:pPr>'
    '<w:rPr><w:color w:val="5B6573"/></w:rPr></w:style>'
    '<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/>'
    '<w:next w:val="Normal"/><w:pPr><w:keepNext/><w:spacing w:before="360" w:after="120"/><w:outlineLvl w:val="0"/></w:pPr>'
    '<w:rPr><w:b/><w:color w:val="1D2B53"/><w:sz w:val="28"/><w:szCs w:val="28"/></w:rPr></w:style>'
    '<w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/>'
    '<w:next w:val="Normal"/><w:pPr><w:keepNext/><w:spacing w:before="200" w:after="80"/><w:outlineLvl w:val="1"/></w:pPr>'
    '<w:rPr><w:b/><w:color w:val="1E7F64"/><w:sz w:val="22"/><w:szCs w:val="22"/></w:rPr></w:style>'
    '<w:style w:type="table" w:styleId="TablaUcal"><w:name w:val="Tabla Ucal"/>'
    '<w:rPr><w:sz w:val="20"/><w:szCs w:val="20"/></w:rPr>'
    '<w:tblPr><w:tblBorders>'
    '<w:top w:val="single" w:sz="4" w:space="0" w:color="B9C2B6"/>'
    '<w:left w:val="single" w:sz="4" w:space="0" w:color="B9C2B6"/>'
    '<w:bottom w:val="single" w:sz="4" w:space="0" w:color="B9C2B6"/>'
    '<w:right w:val="single" w:sz="4" w:space="0" w:color="B9C2B6"/>'
    '<w:insideH w:val="single" w:sz="4" w:space="0" w:color="DCE2DA"/>'
    '<w:insideV w:val="single" w:sz="4" w:space="0" w:color="DCE2DA"/>'
    '</w:tblBorders><w:tblCellMar><w:left w:w="100" w:type="dxa"/><w:right w:w="100" w:type="dxa"/></w:tblCellMar>'
    '</w:tblPr></w:style>'
    '</w:styles>';
