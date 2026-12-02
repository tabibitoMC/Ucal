// "Transformar" de SPSS: crear columnas nuevas a partir de las que ya hay.
//
//   - calcularColumna():  una fórmula por fila. Ej: (p1 + p2) / 2
//   - agruparEnRangos():  convierte un número en un grupo. Ej: edad 19 -> "17 a 20"
//
// Estas funciones NO modifican la tabla: devuelven los valores nuevos y la
// interfaz los agrega como una variable más (así se puede cancelar).

import 'dart:math';

import '../estadistica/formato.dart';
import '../estadistica/intervalos_de_clase.dart';
import '../importar/detectar_tabla.dart' show nombreDeVariableValido;
import '../modelos/dataset.dart';
import 'expresion.dart';

class ColumnaNueva {
  /// Un valor por fila ('' = no se pudo calcular en esa fila).
  final List<String> valores;

  /// Para columnas de grupos: código -> texto. Ej: {'1': '17 a 20'}
  final Map<String, String> etiquetasDeValor;

  /// En cuántas filas quedó vacía (faltaba un dato, división entre 0…).
  final int filasVacias;

  ColumnaNueva(this.valores, {this.etiquetasDeValor = const {}, required this.filasVacias});
}

/// Revisa el nombre de una variable que se va a crear. Devuelve el problema
/// en palabras, o null si el nombre sirve.
String? problemaConNombreNuevo(Dataset datos, String nombre) {
  if (nombre.isEmpty) {
    return 'Escribe un nombre. Ej: promedio';
  }
  if (nombreDeVariableValido(nombre) != nombre.toLowerCase()) {
    return 'Usa solo letras, números y "_" (sin espacios). Ej: nota_final';
  }
  if (datos.indiceDeVariable(nombre) != -1) {
    return 'Ya existe una variable con ese nombre';
  }
  return null;
}

/// Calcula [formula] en cada fila. Lanza FormatException si está mal escrita.
ColumnaNueva calcularColumna(Dataset datos, String formula) {
  final arbol = leerFormula(formula, datos);
  final valores = <String>[];
  var vacias = 0;

  for (final fila in datos.filas) {
    final resultado = arbol.evaluar(fila);
    if (resultado == null) {
      valores.add('');
      vacias++;
    } else {
      valores.add(_numeroParaCelda(resultado));
    }
  }
  return ColumnaNueva(valores, filasVacias: vacias);
}

/// Un rango de "Agrupar en rangos": desde ≤ x ≤ hasta (los dos incluidos).
class Rango {
  final double desde;
  final double hasta;
  final String etiqueta;

  Rango(this.desde, this.hasta, this.etiqueta);
}

/// Pone a cada fila el código del rango donde cae su valor (1, 2, 3…).
/// Si un valor no cae en ningún rango, la celda queda vacía.
ColumnaNueva agruparEnRangos(Dataset datos, int columna, List<Rango> rangos) {
  final valores = <String>[];
  var vacias = 0;

  for (final fila in datos.filas) {
    final codigo = _codigoDelRango(convertirANumero(fila[columna]), rangos);
    if (codigo == null) {
      valores.add('');
      vacias++;
    } else {
      valores.add('$codigo');
    }
  }

  final etiquetas = <String, String>{};
  for (var i = 0; i < rangos.length; i++) {
    etiquetas['${i + 1}'] = rangos[i].etiqueta;
  }
  return ColumnaNueva(valores, etiquetasDeValor: etiquetas, filasVacias: vacias);
}

int? _codigoDelRango(double? valor, List<Rango> rangos) {
  if (valor == null) {
    return null;
  }
  for (var i = 0; i < rangos.length; i++) {
    if (valor >= rangos[i].desde && valor <= rangos[i].hasta) {
      return i + 1;
    }
  }
  return null;
}

/// Rangos sugeridos con Sturges (los mismos de la "Tabla por intervalos"),
/// escritos como se usan en clase: con datos enteros, [17 ; 19> es "17 a 18".
List<Rango> rangosSugeridos(Dataset datos, int columna) {
  final valores = datos.columnaComoNumeros(columna);
  if (valores.length < 2) {
    return [];
  }

  final tabla = construirIntervalosDeClase(valores);
  final unidad = 1 / pow(10, tabla.decimales); // 1 para enteros, 0.1 para 1 decimal…
  final rangos = <Rango>[];

  for (var i = 0; i < tabla.intervalos.length; i++) {
    final intervalo = tabla.intervalos[i];
    final esUltimo = i == tabla.intervalos.length - 1;
    // El último intervalo es cerrado: incluye su límite superior.
    final hasta = esUltimo ? intervalo.limiteSuperior : intervalo.limiteSuperior - unidad;
    final desdeTexto = formatearCorto(intervalo.limiteInferior);
    final hastaTexto = formatearCorto(double.parse(hasta.toStringAsFixed(tabla.decimales)));
    rangos.add(Rango(intervalo.limiteInferior, hasta, '$desdeTexto a $hastaTexto'));
  }
  return rangos;
}

/// 2.5 -> "2.5", 3.0 -> "3", 1/3 -> "0.3333" (hasta 4 decimales).
String _numeroParaCelda(double numero) {
  var texto = numero.toStringAsFixed(4);
  while (texto.endsWith('0')) {
    texto = texto.substring(0, texto.length - 1);
  }
  if (texto.endsWith('.')) {
    texto = texto.substring(0, texto.length - 1);
  }
  return texto == '-0' ? '0' : texto;
}
