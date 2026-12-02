// Fórmulas para "Calcular variable", como en SPSS: (p1 + p2) / 2,
// raiz(peso), edad * 12, etc.
//
// Cómo funciona (es la parte "matemática pesada" de este módulo):
//   1. leerFichas():  el texto se parte en fichas: números, nombres y signos.
//   2. _Lector:       las fichas se ordenan en un árbol según la prioridad de
//                     los operadores (primero ^, luego * /, luego + -).
//   3. Nodo.evaluar(): el árbol se calcula para cada fila de la tabla.
//
// Ejemplo: "2 + p1 * 3" se vuelve el árbol  +(2, *(p1, 3)),  por eso la
// multiplicación se hace antes que la suma.

import 'dart:math';

import '../modelos/dataset.dart';

/// Funciones que se pueden usar en una fórmula (todas reciben un número).
final Map<String, double Function(double)> funcionesDisponibles = {
  'raiz': sqrt,
  'abs': (x) => x.abs(),
  'ln': log,
  'log': (x) => log(x) / ln10,
  'exp': exp,
  'redondear': (x) => x.roundToDouble(),
};

// ---------------------------------------------------------------------------
// 1. Fichas
// ---------------------------------------------------------------------------

enum TipoFicha { numero, nombre, signo }

class Ficha {
  final TipoFicha tipo;
  final String texto;

  Ficha(this.tipo, this.texto);
}

const _signos = '+-*/^()';

List<Ficha> leerFichas(String formula) {
  final fichas = <Ficha>[];
  var i = 0;

  while (i < formula.length) {
    final letra = formula[i];

    if (letra.trim().isEmpty) {
      i++; // espacios: se ignoran
    } else if (_signos.contains(letra)) {
      fichas.add(Ficha(TipoFicha.signo, letra));
      i++;
    } else if (_esDigito(letra)) {
      final inicio = i;
      while (i < formula.length && (_esDigito(formula[i]) || formula[i] == '.' || formula[i] == ',')) {
        i++;
      }
      // Se acepta coma decimal: 2,5 es lo mismo que 2.5
      fichas.add(Ficha(TipoFicha.numero, formula.substring(inicio, i).replaceAll(',', '.')));
    } else if (_esLetraDeNombre(letra)) {
      final inicio = i;
      while (i < formula.length && (_esLetraDeNombre(formula[i]) || _esDigito(formula[i]))) {
        i++;
      }
      fichas.add(Ficha(TipoFicha.nombre, formula.substring(inicio, i)));
    } else {
      throw FormatException('No se entiende el símbolo "$letra" en la fórmula.');
    }
  }
  return fichas;
}

bool _esDigito(String letra) => '0123456789'.contains(letra);

bool _esLetraDeNombre(String letra) {
  return RegExp(r'[A-Za-z_áéíóúÁÉÍÓÚñÑüÜ]').hasMatch(letra);
}

// ---------------------------------------------------------------------------
// 2. El árbol
// ---------------------------------------------------------------------------

/// Una parte de la fórmula. evaluar() devuelve null si falta algún dato
/// en esa fila (o si la cuenta no se puede hacer, como dividir entre 0).
abstract class Nodo {
  double? evaluar(List<String> fila);
}

class _Numero extends Nodo {
  final double valor;
  _Numero(this.valor);

  @override
  double? evaluar(List<String> fila) => valor;
}

class _Variable extends Nodo {
  final int columna;
  _Variable(this.columna);

  @override
  double? evaluar(List<String> fila) => convertirANumero(fila[columna]);
}

class _Negativo extends Nodo {
  final Nodo valor;
  _Negativo(this.valor);

  @override
  double? evaluar(List<String> fila) {
    final x = valor.evaluar(fila);
    return x == null ? null : -x;
  }
}

class _Funcion extends Nodo {
  final double Function(double) funcion;
  final Nodo argumento;
  _Funcion(this.funcion, this.argumento);

  @override
  double? evaluar(List<String> fila) {
    final x = argumento.evaluar(fila);
    if (x == null) {
      return null;
    }
    return _comoResultado(funcion(x));
  }
}

class _Operacion extends Nodo {
  final String signo;
  final Nodo izquierda;
  final Nodo derecha;
  _Operacion(this.signo, this.izquierda, this.derecha);

  @override
  double? evaluar(List<String> fila) {
    final a = izquierda.evaluar(fila);
    final b = derecha.evaluar(fila);
    if (a == null || b == null) {
      return null;
    }
    switch (signo) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '*':
        return a * b;
      case '/':
        return b == 0 ? null : a / b;
      default: // '^'
        return _comoResultado(pow(a, b).toDouble());
    }
  }
}

/// raiz(-1) o ln(0) no dan un número real: la celda queda vacía.
double? _comoResultado(double x) {
  if (x.isNaN || x.isInfinite) {
    return null;
  }
  return x;
}

// ---------------------------------------------------------------------------
// 3. El lector: una función por nivel de prioridad
// ---------------------------------------------------------------------------

/// Convierte el texto de la fórmula en un árbol listo para evaluar.
/// Lanza FormatException con un mensaje claro si algo está mal escrito.
Nodo leerFormula(String formula, Dataset datos) {
  final fichas = leerFichas(formula);
  if (fichas.isEmpty) {
    throw const FormatException('La fórmula está vacía.');
  }
  final lector = _Lector(fichas, datos);
  final arbol = lector.suma();
  if (!lector.terminado) {
    throw FormatException('Sobra "${lector.actual!.texto}" en la fórmula.');
  }
  return arbol;
}

class _Lector {
  final List<Ficha> fichas;
  final Dataset datos;
  var posicion = 0;

  _Lector(this.fichas, this.datos);

  bool get terminado => posicion >= fichas.length;
  Ficha? get actual => terminado ? null : fichas[posicion];

  /// ¿La ficha actual es el signo [signo]? Si es así, la consume.
  bool _tomarSigno(String signo) {
    final ficha = actual;
    if (ficha != null && ficha.tipo == TipoFicha.signo && ficha.texto == signo) {
      posicion++;
      return true;
    }
    return false;
  }

  /// suma  := producto (('+' | '-') producto)*
  Nodo suma() {
    var nodo = producto();
    while (true) {
      if (_tomarSigno('+')) {
        nodo = _Operacion('+', nodo, producto());
      } else if (_tomarSigno('-')) {
        nodo = _Operacion('-', nodo, producto());
      } else {
        return nodo;
      }
    }
  }

  /// producto := potencia (('*' | '/') potencia)*
  Nodo producto() {
    var nodo = potencia();
    while (true) {
      if (_tomarSigno('*')) {
        nodo = _Operacion('*', nodo, potencia());
      } else if (_tomarSigno('/')) {
        nodo = _Operacion('/', nodo, potencia());
      } else {
        return nodo;
      }
    }
  }

  /// potencia := unario ('^' potencia)?    (2^3^2 = 2^(3^2), como en matemática)
  Nodo potencia() {
    final base = unario();
    if (_tomarSigno('^')) {
      return _Operacion('^', base, potencia());
    }
    return base;
  }

  /// unario := '-' unario | elemento
  Nodo unario() {
    if (_tomarSigno('-')) {
      return _Negativo(unario());
    }
    return elemento();
  }

  /// elemento := número | variable | función '(' suma ')' | '(' suma ')'
  Nodo elemento() {
    final ficha = actual;
    if (ficha == null) {
      throw const FormatException('La fórmula termina antes de tiempo (¿falta un número?).');
    }

    if (_tomarSigno('(')) {
      final dentro = suma();
      _cerrarParentesis();
      return dentro;
    }

    posicion++;
    switch (ficha.tipo) {
      case TipoFicha.numero:
        final valor = double.tryParse(ficha.texto);
        if (valor == null) {
          throw FormatException('"${ficha.texto}" no es un número válido.');
        }
        return _Numero(valor);
      case TipoFicha.nombre:
        return _nombre(ficha.texto);
      case TipoFicha.signo:
        throw FormatException('Falta un número o variable antes de "${ficha.texto}".');
    }
  }

  /// Un nombre puede ser una función (si sigue "(") o una variable.
  Nodo _nombre(String nombre) {
    final funcion = funcionesDisponibles[nombre.toLowerCase()];
    if (funcion != null && _tomarSigno('(')) {
      final argumento = suma();
      _cerrarParentesis();
      return _Funcion(funcion, argumento);
    }

    final columna = datos.indiceDeVariable(nombre);
    if (columna < 0) {
      throw FormatException('No existe la variable "$nombre". Revisa el nombre en la Vista de variables.');
    }
    return _Variable(columna);
  }

  void _cerrarParentesis() {
    if (!_tomarSigno(')')) {
      throw const FormatException('Falta cerrar un paréntesis ")".');
    }
  }
}
