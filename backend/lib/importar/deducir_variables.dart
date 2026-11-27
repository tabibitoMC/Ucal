// A partir de una tabla de texto (venga de CSV o de Excel), arma el Dataset
// y adivina el tipo y nivel de cada variable.

import '../modelos/dataset.dart';
import '../modelos/variable.dart';

Dataset construirDatasetDesdeTabla(List<List<String>> tabla) {
  final datos = Dataset();
  final tablaLimpia = _quitarFilasVacias(tabla);

  if (tablaLimpia.isEmpty) {
    return datos;
  }

  // La primera fila son los nombres de las variables.
  final encabezados = tablaLimpia.first;
  final cantidadColumnas = encabezados.length;

  for (var columna = 0; columna < cantidadColumnas; columna++) {
    final nombre = _nombreValido(encabezados[columna], columna);
    datos.agregarVariable(Variable(nombre: nombre));
  }

  // El resto de filas son los casos.
  for (var i = 1; i < tablaLimpia.length; i++) {
    datos.agregarFilaVacia();
    final filaOrigen = tablaLimpia[i];

    for (var columna = 0; columna < cantidadColumnas; columna++) {
      if (columna < filaOrigen.length) {
        datos.escribirCelda(datos.cantidadDeFilas - 1, columna, filaOrigen[columna]);
      }
    }
  }

  // Con los datos ya cargados, adivinamos el tipo de cada variable.
  for (var columna = 0; columna < cantidadColumnas; columna++) {
    deducirTipoDeVariable(datos, columna);
  }

  return datos;
}

/// Decide si la variable es numérica o texto, y su nivel de medida.
/// Regla: si TODOS los valores no vacíos son números, es numérica.
/// Si además son pocos enteros pequeños (como 1, 2, 3), probablemente son
/// códigos de categorías (1 = Hombre, 2 = Mujer), así que la marcamos nominal.
/// Una edad (18, 19, 20...) no cumple esto y queda como escala.
void deducirTipoDeVariable(Dataset datos, int columna) {
  final variable = datos.variables[columna];
  final valores = datos.columnaComoTexto(columna);

  var todosSonNumeros = valores.isNotEmpty;
  for (final valor in valores) {
    if (convertirANumero(valor) == null) {
      todosSonNumeros = false;
      break;
    }
  }

  if (!todosSonNumeros) {
    variable.tipo = TipoVariable.texto;
    variable.nivel = NivelMedida.nominal;
    return;
  }

  variable.tipo = TipoVariable.numerica;
  if (_parecenCodigos(valores)) {
    variable.nivel = NivelMedida.nominal;
  } else {
    variable.nivel = NivelMedida.escala;
  }
}

/// ¿Son códigos de categoría? Máximo 6 valores distintos, todos enteros
/// entre 0 y 9, y cada uno se repite (si no se repiten, son datos sueltos).
bool _parecenCodigos(List<String> valores) {
  final distintos = valores.toSet();

  if (distintos.length > 6 || valores.length < distintos.length * 2) {
    return false;
  }

  for (final valor in distintos) {
    final numero = convertirANumero(valor)!;
    final esEnteroPequeno = numero == numero.roundToDouble() && numero >= 0 && numero <= 9;
    if (!esEnteroPequeno) {
      return false;
    }
  }
  return true;
}

List<List<String>> _quitarFilasVacias(List<List<String>> tabla) {
  final resultado = <List<String>>[];

  for (final fila in tabla) {
    final tieneAlgo = fila.any((celda) => celda.trim().isNotEmpty);
    if (tieneAlgo) {
      resultado.add(fila);
    }
  }
  return resultado;
}

/// Nombre de variable sin espacios raros. Si viene vacío, inventa uno.
String _nombreValido(String nombre, int columna) {
  final limpio = nombre.trim();
  if (limpio.isEmpty) {
    return 'VAR${columna + 1}';
  }
  return limpio;
}
