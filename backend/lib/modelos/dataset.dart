// El Dataset es la tabla completa: variables (columnas) + casos (filas).
//
// Decisión importante: cada celda se guarda como TEXTO, tal cual la escribió
// el usuario (o Gemini). Cuando un análisis necesita números, se convierten
// en ese momento con [columnaComoNumeros]. Así la tabla nunca "pierde" lo que
// se escribió, aunque esté mal, y podemos avisar del error en vez de borrarlo.

import 'variable.dart';

class Dataset {
  final List<Variable> variables = [];
  final List<List<String>> filas = [];

  int get cantidadDeFilas => filas.length;
  int get cantidadDeVariables => variables.length;
  bool get estaVacio => variables.isEmpty;

  // ---------------------------------------------------------------------------
  // Variables (columnas)
  // ---------------------------------------------------------------------------

  void agregarVariable(Variable variable) {
    variables.add(variable);

    // Cada fila que ya existe recibe una celda vacía para la nueva columna.
    for (final fila in filas) {
      fila.add('');
    }
  }

  void eliminarVariable(int columna) {
    variables.removeAt(columna);

    for (final fila in filas) {
      fila.removeAt(columna);
    }
  }

  /// Busca una variable por nombre. Devuelve -1 si no existe.
  int indiceDeVariable(String nombre) {
    final nombreBuscado = nombre.trim().toLowerCase();

    for (var i = 0; i < variables.length; i++) {
      if (variables[i].nombre.toLowerCase() == nombreBuscado) {
        return i;
      }
    }
    return -1;
  }

  // ---------------------------------------------------------------------------
  // Filas (casos)
  // ---------------------------------------------------------------------------

  void agregarFilaVacia() {
    final filaNueva = List<String>.filled(variables.length, '', growable: true);
    filas.add(filaNueva);
  }

  void eliminarFila(int fila) {
    filas.removeAt(fila);
  }

  /// Agrega filas vacías hasta que exista la fila pedida.
  /// Sirve cuando Gemini escribe en la fila 20 y la tabla solo tiene 5.
  void asegurarFila(int fila) {
    while (filas.length <= fila) {
      agregarFilaVacia();
    }
  }

  // ---------------------------------------------------------------------------
  // Celdas
  // ---------------------------------------------------------------------------

  String leerCelda(int fila, int columna) {
    return filas[fila][columna];
  }

  void escribirCelda(int fila, int columna, String valor) {
    asegurarFila(fila);
    filas[fila][columna] = valor.trim();
  }

  // ---------------------------------------------------------------------------
  // Columnas listas para los análisis
  // ---------------------------------------------------------------------------

  /// Todos los valores de una columna como texto, sin las celdas vacías.
  List<String> columnaComoTexto(int columna) {
    final valores = <String>[];

    for (final fila in filas) {
      final celda = fila[columna];
      if (celda.isNotEmpty) {
        valores.add(celda);
      }
    }
    return valores;
  }

  /// Los valores numéricos de una columna. Las celdas vacías o que no son
  /// números se saltan (son "valores perdidos", igual que en SPSS).
  List<double> columnaComoNumeros(int columna) {
    final valores = <double>[];

    for (final fila in filas) {
      final numero = convertirANumero(fila[columna]);
      if (numero != null) {
        valores.add(numero);
      }
    }
    return valores;
  }

  /// Las filas donde AMBAS columnas tienen número, como dos listas paralelas
  /// (x[i] e y[i] son del mismo caso). Lo usan correlación y regresión.
  ({List<double> x, List<double> y}) paresDeNumeros(int columnaX, int columnaY) {
    final x = <double>[];
    final y = <double>[];

    for (final fila in filas) {
      final valorX = convertirANumero(fila[columnaX]);
      final valorY = convertirANumero(fila[columnaY]);
      if (valorX != null && valorY != null) {
        x.add(valorX);
        y.add(valorY);
      }
    }
    return (x: x, y: y);
  }

  /// Cuenta cuántas celdas de toda la tabla están vacías.
  int contarCeldasVacias() {
    var vacias = 0;

    for (final fila in filas) {
      for (final celda in fila) {
        if (celda.isEmpty) {
          vacias++;
        }
      }
    }
    return vacias;
  }

  /// Borra todo para empezar de cero.
  void limpiar() {
    variables.clear();
    filas.clear();
  }
}

/// Convierte un texto a número. Acepta coma decimal ("12,5") porque en Perú
/// y en Excel en español es lo normal. Devuelve null si no es un número.
double? convertirANumero(String texto) {
  final limpio = texto.trim();
  if (limpio.isEmpty) {
    return null;
  }

  // "12,5" -> "12.5". Si ya trae punto, la coma se considera separador de miles.
  String normalizado;
  if (limpio.contains('.')) {
    normalizado = limpio.replaceAll(',', '');
  } else {
    normalizado = limpio.replaceAll(',', '.');
  }

  return double.tryParse(normalizado);
}
