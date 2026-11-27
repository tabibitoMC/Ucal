// Todo análisis devuelve un Resultado con la misma forma.
// Gracias a eso, la interfaz sabe dibujar cualquier análisis sin conocerlo,
// y Gemini (modo revisión) puede leer cualquier resultado como texto.

/// Una tabla de resultados, como las del visor de SPSS.
class TablaResultado {
  final String titulo;
  final List<String> encabezados;
  final List<List<String>> filas;
  final String nota;

  TablaResultado({
    required this.titulo,
    required this.encabezados,
    required this.filas,
    this.nota = '',
  });
}

/// Un paso de la solución: la parte "didáctica" de Ucal.
/// Ejemplo:
///   titulo:      'Media'
///   formula:     'x̄ = Σx / n'
///   sustitucion: 'x̄ = 152 / 10'
///   valor:       '15.2'
class PasoSolucion {
  final String titulo;
  final String formula;
  final String sustitucion;
  final String valor;
  final String explicacion;

  PasoSolucion({
    required this.titulo,
    required this.formula,
    required this.sustitucion,
    required this.valor,
    this.explicacion = '',
  });
}

/// Qué gráfica sugiere el análisis y con qué datos.
enum TipoGrafica {
  ninguna,
  histograma,
  barras,
  dispersion,
  barrasComparativas,
}

class DatosGrafica {
  final TipoGrafica tipo;
  final String titulo;

  /// Para histograma: los valores crudos.
  final List<double> valores;

  /// Para barras: una etiqueta por barra y su altura.
  final List<String> etiquetas;
  final List<double> alturas;

  /// Para dispersión: pares (x, y).
  final List<double> valoresX;
  final List<double> valoresY;

  DatosGrafica({
    required this.tipo,
    required this.titulo,
    this.valores = const [],
    this.etiquetas = const [],
    this.alturas = const [],
    this.valoresX = const [],
    this.valoresY = const [],
  });
}

class Resultado {
  final String titulo;
  final DateTime fecha;
  final List<TablaResultado> tablas;
  final List<PasoSolucion> pasos;
  final List<String> advertencias;
  final String interpretacion;
  final DatosGrafica? grafica;

  Resultado({
    required this.titulo,
    required this.tablas,
    this.pasos = const [],
    this.advertencias = const [],
    this.interpretacion = '',
    this.grafica,
  }) : fecha = DateTime.now();

  /// Convierte el resultado a texto plano para que Gemini lo pueda leer.
  String comoTexto() {
    final texto = StringBuffer();
    texto.writeln('### $titulo');

    for (final tabla in tablas) {
      texto.writeln();
      texto.writeln(tabla.titulo);
      texto.writeln(tabla.encabezados.join(' | '));
      for (final fila in tabla.filas) {
        texto.writeln(fila.join(' | '));
      }
    }

    if (pasos.isNotEmpty) {
      texto.writeln();
      texto.writeln('Pasos:');
      for (final paso in pasos) {
        texto.writeln('- ${paso.titulo}: ${paso.sustitucion} = ${paso.valor}');
      }
    }

    if (advertencias.isNotEmpty) {
      texto.writeln();
      texto.writeln('Advertencias: ${advertencias.join('; ')}');
    }

    if (interpretacion.isNotEmpty) {
      texto.writeln();
      texto.writeln('Interpretación: $interpretacion');
    }

    return texto.toString();
  }
}
