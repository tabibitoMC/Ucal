// Una variable es una columna de la tabla de datos (como en la "Vista de variables" de SPSS).

/// Qué tipo de valores guarda la columna.
enum TipoVariable {
  numerica,
  texto,
}

/// Nivel de medida: decide qué análisis y qué gráficas tienen sentido.
enum NivelMedida {
  nominal, // categorías sin orden: sexo, carrera, color
  ordinal, // categorías con orden: nivel de satisfacción 1-5
  escala,  // números de verdad: edad, nota, peso
}

class Variable {
  String nombre;
  String etiqueta;
  TipoVariable tipo;
  NivelMedida nivel;

  /// Traduce códigos a texto. Ejemplo: {'1': 'Hombre', '2': 'Mujer'}
  Map<String, String> etiquetasDeValor;

  Variable({
    required this.nombre,
    this.etiqueta = '',
    this.tipo = TipoVariable.numerica,
    this.nivel = NivelMedida.escala,
    Map<String, String>? etiquetasDeValor,
  }) : etiquetasDeValor = etiquetasDeValor ?? {};

  /// El nombre que se muestra en tablas y gráficas.
  /// Si la variable tiene etiqueta, se usa la etiqueta.
  String get nombreVisible {
    if (etiqueta.isEmpty) {
      return nombre;
    }
    return etiqueta;
  }

  /// Devuelve la etiqueta de un valor, o el mismo valor si no tiene etiqueta.
  String textoDeValor(String valor) {
    return etiquetasDeValor[valor] ?? valor;
  }
}
