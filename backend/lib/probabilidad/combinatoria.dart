// Técnicas de conteo: ¿de cuántas formas se puede elegir u ordenar?
//
// Se usa BigInt (enteros sin límite) porque los factoriales crecen muy rápido:
// 25! ya no cabe en un número normal.

import '../modelos/resultado.dart';

/// Los tipos de conteo que ofrece la calculadora.
enum TipoConteo {
  permutacion, // ordenar r de n, sin repetir:         n! / (n - r)!
  combinacion, // elegir r de n, el orden no importa:  n! / (r! (n - r)!)
  permutacionConRepeticion, // r posiciones, cada una con n opciones: n^r
  combinacionConRepeticion, // elegir r de n pudiendo repetir: C(n + r - 1, r)
  permutacionCircular, // ordenar n en círculo: (n - 1)!
}

BigInt factorial(int n) {
  var producto = BigInt.one;
  for (var i = 2; i <= n; i++) {
    producto *= BigInt.from(i);
  }
  return producto;
}

/// nPr = n! / (n - r)!  (se multiplica solo lo necesario: n · (n-1) · … · (n-r+1))
BigInt permutaciones(int n, int r) {
  var producto = BigInt.one;
  for (var i = n - r + 1; i <= n; i++) {
    producto *= BigInt.from(i);
  }
  return producto;
}

/// nCr = nPr / r!
BigInt combinaciones(int n, int r) {
  return permutaciones(n, r) ~/ factorial(r);
}

/// Calcula un conteo y arma su explicación paso a paso.
/// [r] no se usa en la permutación circular.
Resultado calcularConteo(TipoConteo tipo, int n, int r) {
  final error = _validar(tipo, n, r);
  if (error != null) {
    return Resultado(titulo: 'Técnicas de conteo', tablas: [], advertencias: [error]);
  }

  switch (tipo) {
    case TipoConteo.permutacion:
      return _armar(
        titulo: 'Permutación: $n objetos tomados de $r en $r',
        formula: 'P(n, r) = n! / (n - r)!',
        sustitucion: 'P($n, $r) = $n! / ${n - r}!',
        total: permutaciones(n, r),
        cuandoSeUsa: 'Importa el orden y no se repite: por ejemplo, elegir presidente, '
            'secretario y tesorero entre $n personas.',
        frase: 'formas de ordenar $r elementos elegidos entre $n',
      );
    case TipoConteo.combinacion:
      return _armar(
        titulo: 'Combinación: $n objetos tomados de $r en $r',
        formula: 'C(n, r) = n! / (r! · (n - r)!)',
        sustitucion: 'C($n, $r) = $n! / ($r! · ${n - r}!)',
        total: combinaciones(n, r),
        cuandoSeUsa: 'NO importa el orden: por ejemplo, formar un equipo de $r personas '
            'entre $n (da igual quién se eligió primero).',
        frase: 'grupos distintos de $r elementos elegidos entre $n',
      );
    case TipoConteo.permutacionConRepeticion:
      return _armar(
        titulo: 'Permutación con repetición: $n opciones en $r posiciones',
        formula: 'PR = n^r',
        sustitucion: 'PR = $n^$r',
        total: BigInt.from(n).pow(r),
        cuandoSeUsa: 'Cada posición puede repetir valores: por ejemplo, una clave de $r '
            'dígitos con $n símbolos posibles.',
        frase: 'secuencias posibles de $r posiciones con $n opciones cada una',
      );
    case TipoConteo.combinacionConRepeticion:
      return _armar(
        titulo: 'Combinación con repetición: $r elementos de $n tipos',
        formula: 'CR(n, r) = C(n + r - 1, r)',
        sustitucion: 'CR($n, $r) = C(${n + r - 1}, $r)',
        total: combinaciones(n + r - 1, r),
        cuandoSeUsa: 'Se puede repetir y NO importa el orden: por ejemplo, elegir $r '
            'helados entre $n sabores (se puede repetir sabor).',
        frase: 'formas de elegir $r elementos entre $n tipos, pudiendo repetir',
      );
    case TipoConteo.permutacionCircular:
      return _armar(
        titulo: 'Permutación circular de $n objetos',
        formula: 'PC = (n - 1)!',
        sustitucion: 'PC = ($n - 1)! = ${n - 1}!',
        total: factorial(n - 1),
        cuandoSeUsa: 'Ordenar alrededor de un círculo (una mesa redonda): girar a todos '
            'no cuenta como un orden nuevo, por eso se fija uno y se ordenan los demás.',
        frase: 'formas de sentar a $n personas en una mesa redonda',
      );
  }
}

String? _validar(TipoConteo tipo, int n, int r) {
  if (n < 1) {
    return 'n debe ser un entero mayor o igual a 1.';
  }
  if (n > 1000 || r > 1000) {
    return 'Usa valores de hasta 1000 (el resultado sería un número gigantesco).';
  }
  if (tipo == TipoConteo.permutacionCircular) {
    return null;
  }
  if (r < 0) {
    return 'r no puede ser negativo.';
  }
  final sinRepeticion = tipo == TipoConteo.permutacion || tipo == TipoConteo.combinacion;
  if (sinRepeticion && r > n) {
    return 'Sin repetición no se pueden tomar más elementos (r = $r) de los que hay (n = $n).';
  }
  return null;
}

Resultado _armar({
  required String titulo,
  required String formula,
  required String sustitucion,
  required BigInt total,
  required String cuandoSeUsa,
  required String frase,
}) {
  final texto = formatearEntero(total);

  return Resultado(
    titulo: titulo,
    tablas: [
      TablaResultado(
        titulo: 'Resultado',
        encabezados: ['Fórmula', 'Total'],
        filas: [
          [formula, texto],
        ],
      ),
    ],
    pasos: [
      PasoSolucion(
        titulo: 'Cuándo se usa',
        formula: formula,
        sustitucion: sustitucion,
        valor: texto,
        explicacion: cuandoSeUsa,
      ),
    ],
    interpretacion: 'Hay $texto $frase.',
  );
}

/// 1234567 -> "1 234 567" (espacios cada 3 cifras, como se escribe en clase).
String formatearEntero(BigInt numero) {
  final cifras = numero.toString();
  final texto = StringBuffer();

  for (var i = 0; i < cifras.length; i++) {
    final faltan = cifras.length - i;
    if (i > 0 && faltan % 3 == 0) {
      texto.write(' ');
    }
    texto.write(cifras[i]);
  }
  return texto.toString();
}
