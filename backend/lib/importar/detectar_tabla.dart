// Encuentra la tabla de datos dentro de un archivo "real" y la convierte en Dataset.
//
// Los archivos que usa la gente casi nunca empiezan limpios en la celda A1.
// Suelen traer cosas como:
//
//   A1: "Registro de notas - Estadística I"     <- título
//   A2: "Profesor: J. Pérez"                     <- nota suelta
//   (fila vacía)
//   A4: Alumno | Sexo | Edad | Nota              <- AQUÍ empieza la tabla
//   A5: Ana    | F    | 20   | 15
//
// Antes tomábamos la fila 1 como nombres de columnas, y por eso aparecían
// "VAR1", "VAR2"... Ahora:
//   1. Quitamos filas vacías.
//   2. Saltamos las filas de título (las que tienen muy pocas celdas llenas).
//   3. Vemos si la primera fila de la tabla son nombres o ya son datos.
//   4. Quitamos columnas vacías (Excel a veces trae columnas solo con formato).
//   5. Avisamos al usuario de todo lo que hicimos.

import '../modelos/dataset.dart';
import '../modelos/variable.dart';
import 'deducir_variables.dart';
import 'lector_xlsx.dart';

/// El Dataset importado más los avisos para mostrarle al usuario.
class ResultadoImportacion {
  final Dataset datos;
  final List<String> avisos;

  ResultadoImportacion(this.datos, this.avisos);
}

/// [nombresConLetras]: en Excel una columna sin nombre se llama por su letra
/// ("columna_C"); en CSV, por su número ("columna_3").
ResultadoImportacion construirDatasetDesdeTabla(
  List<List<String>> tablaCruda, {
  bool nombresConLetras = false,
}) {
  final avisos = <String>[];

  // Paso 1: limpiar espacios y quitar las filas totalmente vacías.
  // Guardamos el número de fila original para los avisos.
  final filas = <List<String>>[];
  final numerosDeFila = <int>[];
  for (var i = 0; i < tablaCruda.length; i++) {
    final fila = _limpiarFila(tablaCruda[i]);
    if (_contarLlenas(fila) > 0) {
      filas.add(fila);
      numerosDeFila.add(i + 1);
    }
  }

  if (filas.isEmpty) {
    return ResultadoImportacion(Dataset(), ['El archivo no tiene datos.']);
  }

  // Paso 2: saltar las filas de título y notas de arriba.
  final inicio = _filaDondeEmpiezaLaTabla(filas);
  if (inicio > 0) {
    final ignoradas = <String>[];
    for (var i = 0; i < inicio; i++) {
      ignoradas.add('"${_textoDeFila(filas[i])}"');
    }
    avisos.add(
      'Se saltaron ${inicio == 1 ? 'la fila' : 'las $inicio filas'} de título o notas de arriba: '
      '${ignoradas.join(', ')}.',
    );
  }
  final tabla = filas.sublist(inicio);

  // Paso 3: ¿la primera fila son nombres de columnas o ya son datos?
  final tieneEncabezados = _pareceEncabezado(tabla.first) && tabla.length > 1;
  final encabezados = tieneEncabezados ? tabla.first : <String>[];
  final filasDeDatos = tieneEncabezados ? tabla.sublist(1) : tabla;

  if (!tieneEncabezados) {
    avisos.add(
      'La tabla no tenía nombres de columnas (la primera fila ya eran números), '
      'así que se llamaron por su ${nombresConLetras ? 'letra' : 'número'}. '
      'Cámbialos en "Vista de variables".',
    );
  }

  // Paso 4: decidir qué columnas se quedan (las que tienen nombre o algún dato).
  final anchoMaximo = _anchoMaximo(tabla);
  final columnasUtiles = <int>[];
  final columnasVacias = <String>[];

  for (var columna = 0; columna < anchoMaximo; columna++) {
    final tieneNombre = columna < encabezados.length && encabezados[columna].isNotEmpty;
    final tieneDatos = _columnaTieneDatos(filasDeDatos, columna);

    if (tieneDatos || tieneNombre) {
      columnasUtiles.add(columna);
    } else {
      columnasVacias.add(_nombreDeColumna(columna, nombresConLetras));
    }
  }

  if (columnasVacias.isNotEmpty && columnasVacias.length <= 5) {
    avisos.add('Se quitaron columnas vacías: ${columnasVacias.join(', ')}.');
  } else if (columnasVacias.length > 5) {
    avisos.add('Se quitaron ${columnasVacias.length} columnas vacías.');
  }

  // Paso 5: crear las variables con nombres válidos y sin repetir.
  final datos = Dataset();
  final columnasSinNombre = <String>[];

  for (final columna in columnasUtiles) {
    final textoOriginal = columna < encabezados.length ? encabezados[columna] : '';
    var nombre = nombreDeVariableValido(textoOriginal);

    if (nombre.isEmpty) {
      nombre = 'columna_${_nombreDeColumna(columna, nombresConLetras)}';
      if (tieneEncabezados) {
        columnasSinNombre.add(_nombreDeColumna(columna, nombresConLetras));
      }
    }
    nombre = _sinRepetir(nombre, datos);

    // Si al limpiar el nombre cambió algo (ej: "Nota final" -> "nota_final",
    // o "Promedio" -> "promedio"), el original se guarda como etiqueta para
    // que tablas y gráficas muestren el encabezado tal como se escribió.
    final etiqueta = textoOriginal.trim() != nombre ? textoOriginal.trim() : '';
    datos.agregarVariable(Variable(nombre: nombre, etiqueta: etiqueta));
  }

  if (columnasSinNombre.isNotEmpty) {
    avisos.add(
      'La${columnasSinNombre.length > 1 ? 's' : ''} columna${columnasSinNombre.length > 1 ? 's' : ''} '
      '${columnasSinNombre.join(', ')} no tenía${columnasSinNombre.length > 1 ? 'n' : ''} nombre. '
      'Ponle uno en "Vista de variables".',
    );
  }

  // Paso 6: copiar los datos, solo de las columnas útiles.
  for (final filaOrigen in filasDeDatos) {
    datos.agregarFilaVacia();
    final filaDestino = datos.cantidadDeFilas - 1;

    for (var i = 0; i < columnasUtiles.length; i++) {
      final columnaOrigen = columnasUtiles[i];
      if (columnaOrigen < filaOrigen.length) {
        datos.escribirCelda(filaDestino, i, filaOrigen[columnaOrigen]);
      }
    }
  }

  // Paso 7: adivinar el tipo y nivel de cada variable.
  for (var columna = 0; columna < datos.cantidadDeVariables; columna++) {
    deducirTipoDeVariable(datos, columna);
  }

  return ResultadoImportacion(datos, avisos);
}

/// Convierte un encabezado en un nombre de variable: minúsculas, sin espacios
/// ni símbolos. "Nota final (0-20)" -> "nota_final_0_20". Vacío si no queda nada.
String nombreDeVariableValido(String texto) {
  final minusculas = texto.trim().toLowerCase();

  final resultado = StringBuffer();
  var ultimoFueGuion = false;

  for (final letra in minusculas.split('')) {
    final esValida = RegExp(r'[a-z0-9áéíóúñü]').hasMatch(letra);
    if (esValida) {
      resultado.write(letra);
      ultimoFueGuion = false;
    } else if (!ultimoFueGuion && resultado.isNotEmpty) {
      resultado.write('_'); // espacios y símbolos se vuelven un solo "_"
      ultimoFueGuion = true;
    }
  }

  var nombre = resultado.toString();
  if (nombre.endsWith('_')) {
    nombre = nombre.substring(0, nombre.length - 1);
  }
  return nombre;
}

// -----------------------------------------------------------------------------
// Funciones de ayuda
// -----------------------------------------------------------------------------

List<String> _limpiarFila(List<String> fila) {
  final limpia = <String>[];
  for (final celda in fila) {
    limpia.add(celda.trim());
  }
  return limpia;
}

int _contarLlenas(List<String> fila) {
  var llenas = 0;
  for (final celda in fila) {
    if (celda.isNotEmpty) {
      llenas++;
    }
  }
  return llenas;
}

int _anchoMaximo(List<List<String>> filas) {
  var ancho = 0;
  for (final fila in filas) {
    if (fila.length > ancho) {
      ancho = fila.length;
    }
  }
  return ancho;
}

/// La tabla empieza en la primera fila que tiene "bastantes" celdas llenas:
/// al menos la mitad de las de la fila más llena (y mínimo 2).
/// Un título ocupa 1 celda, así que se salta.
int _filaDondeEmpiezaLaTabla(List<List<String>> filas) {
  var masLlena = 0;
  for (final fila in filas) {
    final llenas = _contarLlenas(fila);
    if (llenas > masLlena) {
      masLlena = llenas;
    }
  }

  // Si la tabla tiene una sola columna, no hay forma de distinguir un título.
  if (masLlena <= 1) {
    return 0;
  }

  var minimo = (masLlena / 2).ceil();
  if (minimo < 2) {
    minimo = 2;
  }

  for (var i = 0; i < filas.length; i++) {
    if (_contarLlenas(filas[i]) >= minimo) {
      return i;
    }
  }
  return 0;
}

/// Una fila es de nombres si la mayoría de sus celdas llenas NO son números.
/// "Alumno | Edad | Nota" -> sí.   "15 | 20 | 14" -> no.
bool _pareceEncabezado(List<String> fila) {
  var textos = 0;
  var numeros = 0;

  for (final celda in fila) {
    if (celda.isEmpty) {
      continue;
    }
    if (convertirANumero(celda) == null) {
      textos++;
    } else {
      numeros++;
    }
  }
  return textos > numeros;
}

bool _columnaTieneDatos(List<List<String>> filas, int columna) {
  for (final fila in filas) {
    if (columna < fila.length && fila[columna].isNotEmpty) {
      return true;
    }
  }
  return false;
}

String _nombreDeColumna(int columna, bool conLetras) {
  if (conLetras) {
    return letraDeColumna(columna);
  }
  return '${columna + 1}';
}

/// Si ya existe "nota", la siguiente se llama "nota_2", luego "nota_3"...
String _sinRepetir(String nombre, Dataset datos) {
  if (datos.indiceDeVariable(nombre) == -1) {
    return nombre;
  }

  var numero = 2;
  while (datos.indiceDeVariable('${nombre}_$numero') != -1) {
    numero++;
  }
  return '${nombre}_$numero';
}

/// Un resumen corto de una fila para los avisos: "Registro de notas - Esta…"
String _textoDeFila(List<String> fila) {
  final partes = <String>[];
  for (final celda in fila) {
    if (celda.isNotEmpty) {
      partes.add(celda);
    }
  }

  final texto = partes.join(' ');
  if (texto.length <= 40) {
    return texto;
  }
  return '${texto.substring(0, 39)}…';
}
