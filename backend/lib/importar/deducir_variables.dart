// Adivina el tipo (número o texto) y el nivel de medida de cada variable
// mirando los datos que tiene.

import '../modelos/dataset.dart';
import '../modelos/variable.dart';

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
