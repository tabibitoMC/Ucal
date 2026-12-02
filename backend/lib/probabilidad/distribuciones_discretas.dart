// Distribuciones discretas: binomial y Poisson.
//
//   Binomial(n, p): n intentos independientes, cada uno con probabilidad p
//                   de "éxito". X = cuántos éxitos hubo.
//   Poisson(λ):     sucesos que ocurren al azar en un intervalo (de tiempo,
//                   de espacio…) con un promedio λ. X = cuántos ocurrieron.
//
// Las dos comparten la misma forma de responder la consulta (sumar P(X = k)
// en el rango pedido), así que esa parte está una sola vez en _resolver().

import 'dart:math';

import '../distribuciones/funciones_especiales.dart';
import '../estadistica/formato.dart';
import '../modelos/resultado.dart';
import 'consulta.dart';

/// P(X = k) en la binomial. Se calcula con logaritmos para que n grande
/// (ej: n = 500) no desborde los factoriales.
double probabilidadBinomial(int k, int n, double p) {
  if (k < 0 || k > n) {
    return 0;
  }
  final logCombinaciones = logGamma(n + 1.0) - logGamma(k + 1.0) - logGamma(n - k + 1.0);
  return exp(logCombinaciones + k * log(p) + (n - k) * log(1 - p));
}

/// P(X = k) en la Poisson: e^(-λ) · λ^k / k!
double probabilidadPoisson(int k, double lambda) {
  if (k < 0) {
    return 0;
  }
  return exp(-lambda + k * log(lambda) - logGamma(k + 1.0));
}

Resultado calcularBinomial(int n, double p, Consulta consulta) {
  if (n < 1 || n > 10000) {
    return _error('Binomial', 'n debe ser un entero entre 1 y 10 000.');
  }
  if (p <= 0 || p >= 1) {
    return _error('Binomial', 'p debe estar entre 0 y 1 (ej: 0.25 para un 25 %).');
  }

  final q = 1 - p;
  final textoP = formatearCorto(p);
  final textoQ = formatearCorto(q);

  return _resolver(
    nombre: 'Binomial (n = $n, p = $textoP)',
    consulta: consulta,
    maximo: n,
    probabilidad: (k) => probabilidadBinomial(k, n, p),
    media: n * p,
    varianza: n * p * q,
    pasosIniciales: [
      PasoSolucion(
        titulo: 'Parámetros',
        formula: 'n = intentos, p = P(éxito), q = 1 - p',
        sustitucion: 'n = $n, p = $textoP, q = 1 - $textoP',
        valor: 'q = $textoQ',
      ),
      PasoSolucion(
        titulo: 'Fórmula de la binomial',
        formula: 'P(X = k) = C(n, k) · p^k · q^(n - k)',
        sustitucion: 'C(n, k) cuenta de cuántas formas pueden caer los k éxitos',
        valor: 'X puede valer 0, 1, …, $n',
      ),
    ],
    sustitucion: (k) => 'C($n, $k) · $textoP^$k · $textoQ^${n - k}',
    formulaMedia: 'μ = n · p,  σ² = n · p · q',
  );
}

Resultado calcularPoisson(double lambda, Consulta consulta) {
  if (lambda <= 0 || lambda > 1000) {
    return _error('Poisson', 'λ (el promedio) debe ser mayor que 0 y como máximo 1000.');
  }

  final textoL = formatearCorto(lambda);

  return _resolver(
    nombre: 'Poisson (λ = $textoL)',
    consulta: consulta,
    maximo: null, // la Poisson no tiene un máximo: X puede ser 0, 1, 2, …
    probabilidad: (k) => probabilidadPoisson(k, lambda),
    media: lambda,
    varianza: lambda,
    pasosIniciales: [
      PasoSolucion(
        titulo: 'Parámetro',
        formula: 'λ = promedio de sucesos por intervalo',
        sustitucion: 'λ = $textoL',
        valor: 'X puede valer 0, 1, 2, …',
        explicacion: 'Si el promedio está dado para otro intervalo, primero se ajusta. '
            'Ej: 4 por hora equivale a λ = 2 en media hora.',
      ),
      PasoSolucion(
        titulo: 'Fórmula de Poisson',
        formula: 'P(X = k) = e^(-λ) · λ^k / k!',
        sustitucion: 'Con e ≈ 2.71828',
        valor: '',
      ),
    ],
    sustitucion: (k) => 'e^(-$textoL) · $textoL^$k / $k!',
    formulaMedia: 'μ = λ,  σ² = λ',
  );
}

/// La parte común: valida la consulta, suma las probabilidades, arma la
/// tabla de la distribución, los pasos y la gráfica.
Resultado _resolver({
  required String nombre,
  required Consulta consulta,
  required int? maximo,
  required double Function(int k) probabilidad,
  required double media,
  required double varianza,
  required List<PasoSolucion> pasosIniciales,
  required String Function(int k) sustitucion,
  required String formulaMedia,
}) {
  final error = _validarConsulta(consulta, maximo);
  if (error != null) {
    return _error(nombre, error);
  }

  final textoConsulta = consulta.texto(formatearCorto);
  final a = consulta.a.round();

  // Paso 1: qué valores de k entran en la suma.
  var desde = 0;
  var hasta = maximo ?? a;
  switch (consulta.tipo) {
    case TipoConsulta.igual:
      desde = a;
      hasta = a;
    case TipoConsulta.menorOIgual:
      hasta = a;
    case TipoConsulta.mayorOIgual:
      desde = a;
    case TipoConsulta.entre:
      desde = a;
      hasta = consulta.b.round();
  }
  if (maximo != null && hasta > maximo) {
    hasta = maximo;
  }

  // Paso 2: la probabilidad. Para "X ≥ a" se usa el complemento, porque
  // en la Poisson los valores siguen hasta el infinito.
  final pasos = [...pasosIniciales];
  double resultado;
  if (consulta.tipo == TipoConsulta.mayorOIgual) {
    final menores = _sumar(probabilidad, 0, a - 1);
    resultado = 1 - menores;
    pasos.add(_pasoDeSuma('P(X ≤ ${a - 1})', 0, a - 1, probabilidad, sustitucion));
    pasos.add(PasoSolucion(
      titulo: 'Complemento',
      formula: 'P(X ≥ a) = 1 - P(X ≤ a - 1)',
      sustitucion: '$textoConsulta = 1 - ${formatear(menores, decimales: 4)}',
      valor: formatear(resultado, decimales: 4),
      explicacion: 'Es más corto restar de 1 que sumar todos los valores desde $a en adelante.',
    ));
  } else {
    resultado = _sumar(probabilidad, desde, hasta);
    pasos.add(_pasoDeSuma(textoConsulta, desde, hasta, probabilidad, sustitucion));
  }

  pasos.add(PasoSolucion(
    titulo: 'Media y varianza',
    formula: formulaMedia,
    sustitucion: 'μ = ${formatear(media)}, σ² = ${formatear(varianza)}',
    valor: 'σ = ${formatear(sqrt(varianza))}',
    explicacion: 'La media es el número de éxitos (o sucesos) que se espera en promedio.',
  ));

  // Paso 3: la tabla de la distribución (los valores con probabilidad visible).
  final rango = _rangoDeLaTabla(probabilidad, maximo, consulta);
  final filas = <List<String>>[];
  final etiquetas = <String>[];
  final alturas = <double>[];
  final resaltadas = <bool>[];
  var acumulada = _sumar(probabilidad, 0, rango.desde - 1);

  for (var k = rango.desde; k <= rango.hasta; k++) {
    final pk = probabilidad(k);
    acumulada += pk;
    filas.add(['$k', formatear(pk, decimales: 4), formatear(acumulada, decimales: 4)]);
    etiquetas.add('$k');
    alturas.add(pk);
    resaltadas.add(consulta.incluye(k.toDouble()));
  }

  final porcentaje = formatear(resultado * 100, decimales: 2);

  return Resultado(
    titulo: '$textoConsulta en una $nombre',
    tablas: [
      TablaResultado(
        titulo: 'Resultado',
        encabezados: ['Probabilidad', 'Valor', 'Porcentaje'],
        filas: [
          [textoConsulta, formatear(resultado, decimales: 4), '$porcentaje %'],
        ],
      ),
      TablaResultado(
        titulo: 'Medidas de la distribución',
        encabezados: ['Medida', 'Valor'],
        filas: [
          ['Media (μ)', formatear(media)],
          ['Varianza (σ²)', formatear(varianza)],
          ['Desviación estándar (σ)', formatear(sqrt(varianza))],
        ],
      ),
      TablaResultado(
        titulo: 'Tabla de la distribución',
        encabezados: ['k', 'P(X = k)', 'P(X ≤ k)'],
        filas: filas,
      ),
    ],
    pasos: pasos,
    interpretacion: 'La probabilidad pedida, $textoConsulta, es ${formatear(resultado, decimales: 4)}: '
        'ocurre aproximadamente en el $porcentaje % de los casos. En promedio se esperan '
        '${formatear(media, decimales: 2)}.',
    grafica: DatosGrafica(
      tipo: TipoGrafica.distribucion,
      titulo: 'Distribución $nombre',
      tituloEjeX: 'k',
      tituloEjeY: 'P(X = k)',
      etiquetas: etiquetas,
      alturas: alturas,
      resaltadas: resaltadas,
    ),
  );
}

String? _validarConsulta(Consulta consulta, int? maximo) {
  final valores = [consulta.a, if (consulta.tipo == TipoConsulta.entre) consulta.b];
  for (final valor in valores) {
    if (valor < 0 || valor != valor.roundToDouble()) {
      return 'Los valores de X son conteos: usa enteros desde 0 (no ${formatearCorto(valor)}).';
    }
    if (maximo != null && valor > maximo) {
      return 'X no puede pasar de $maximo (el número de intentos).';
    }
  }
  if (consulta.tipo == TipoConsulta.entre && consulta.a > consulta.b) {
    return 'En "entre a y b", a debe ser menor o igual que b.';
  }
  return null;
}

double _sumar(double Function(int k) probabilidad, int desde, int hasta) {
  var suma = 0.0;
  for (var k = desde; k <= hasta; k++) {
    suma += probabilidad(k);
  }
  return suma;
}

/// El paso "sumar P(X = k) desde..hasta". Si son muchos términos, se muestran
/// los dos primeros y se indica cuántos son, para no llenar la pantalla.
PasoSolucion _pasoDeSuma(
  String textoConsulta,
  int desde,
  int hasta,
  double Function(int k) probabilidad,
  String Function(int k) sustitucion,
) {
  final total = _sumar(probabilidad, desde, hasta);
  final cantidad = hasta - desde + 1;

  if (cantidad <= 0) {
    return PasoSolucion(
      titulo: 'Sumar las probabilidades',
      formula: textoConsulta,
      sustitucion: 'No hay valores que sumar',
      valor: '0',
    );
  }
  if (cantidad == 1) {
    return PasoSolucion(
      titulo: 'Reemplazar en la fórmula',
      formula: textoConsulta,
      sustitucion: '$textoConsulta = ${sustitucion(desde)}',
      valor: formatear(total, decimales: 4),
    );
  }

  final terminos = <String>[];
  final mostrar = cantidad <= 4 ? cantidad : 2;
  for (var k = desde; k < desde + mostrar; k++) {
    terminos.add('${formatear(probabilidad(k), decimales: 4)} [k=$k]');
  }
  final resto = cantidad > 4 ? ' + … (son $cantidad términos)' : '';

  return PasoSolucion(
    titulo: 'Sumar las probabilidades',
    formula: '$textoConsulta = P(X = $desde) + … + P(X = $hasta)',
    sustitucion: '${terminos.join(' + ')}$resto',
    valor: formatear(total, decimales: 4),
    explicacion: 'Cada término sale de la fórmula. Ej: P(X = $desde) = ${sustitucion(desde)}.',
  );
}

/// Qué valores de k se muestran en la tabla y la gráfica: los que tienen
/// probabilidad visible (hasta acumular 99.99 %) y los de la consulta.
/// Se devuelven dos números a la vez con un "record": (desde: …, hasta: …).
({int desde, int hasta}) _rangoDeLaTabla(
  double Function(int k) probabilidad,
  int? maximo,
  Consulta consulta,
) {
  const limiteDeFilas = 60;
  final limite = maximo ?? 5000;

  // Una binomial chica se muestra completa (0..n), como en los ejercicios.
  if (maximo != null && maximo <= 50) {
    return (desde: 0, hasta: maximo);
  }

  var hasta = 0;
  var acumulada = probabilidad(0);
  while (acumulada < 0.9999 && hasta < limite) {
    hasta++;
    acumulada += probabilidad(hasta);
  }
  final mayorConsultado = consulta.tipo == TipoConsulta.entre ? consulta.b.round() : consulta.a.round();
  hasta = max(hasta, min(mayorConsultado, limite));

  // Si son demasiadas filas, empezamos donde la probabilidad ya se nota.
  var desde = 0;
  while (hasta - desde + 1 > limiteDeFilas && probabilidad(desde) < 1e-4) {
    desde++;
  }
  return (desde: desde, hasta: hasta);
}

Resultado _error(String nombre, String mensaje) {
  return Resultado(titulo: 'Distribución $nombre', tablas: [], advertencias: [mensaje]);
}
