// Distribución normal N(μ, σ): la campana de Gauss.
// Se resuelve como en clase: se tipifica (z = (x - μ) / σ) y se busca
// P(Z ≤ z) en la tabla de la normal estándar.

import 'dart:math';

import '../distribuciones/distribuciones.dart';
import '../estadistica/formato.dart';
import '../modelos/resultado.dart';
import 'consulta.dart';

Resultado calcularNormal(double media, double desviacion, Consulta consulta) {
  final nombre = 'Normal (μ = ${formatearCorto(media)}, σ = ${formatearCorto(desviacion)})';

  if (desviacion <= 0) {
    return _error(nombre, 'La desviación estándar σ debe ser mayor que 0.');
  }
  if (consulta.tipo == TipoConsulta.igual) {
    return _error(
      nombre,
      'En una variable continua P(X = a) siempre es 0. Pregunta por un rango: '
      'P(X ≤ a), P(X ≥ a) o entre a y b.',
    );
  }
  if (consulta.tipo == TipoConsulta.entre && consulta.a > consulta.b) {
    return _error(nombre, 'En "entre a y b", a debe ser menor o igual que b.');
  }

  final textoConsulta = consulta.texto(formatearCorto);
  final za = (consulta.a - media) / desviacion;
  final zb = (consulta.b - media) / desviacion;
  final fa = probabilidadNormal(za);
  final fb = probabilidadNormal(zb);

  // Paso 1: tipificar.
  final pasos = [
    PasoSolucion(
      titulo: 'Tipificar',
      formula: 'z = (x - μ) / σ',
      sustitucion: 'z = (${formatearCorto(consulta.a)} - ${formatearCorto(media)}) / ${formatearCorto(desviacion)}',
      valor: 'z = ${formatear(za, decimales: 2)}',
      explicacion: 'z dice a cuántas desviaciones estándar está x de la media.',
    ),
    if (consulta.tipo == TipoConsulta.entre)
      PasoSolucion(
        titulo: 'Tipificar el segundo valor',
        formula: 'z = (x - μ) / σ',
        sustitucion: 'z = (${formatearCorto(consulta.b)} - ${formatearCorto(media)}) / ${formatearCorto(desviacion)}',
        valor: 'z = ${formatear(zb, decimales: 2)}',
      ),
  ];

  // Paso 2: buscar en la tabla y combinar.
  double resultado;
  switch (consulta.tipo) {
    case TipoConsulta.menorOIgual:
      resultado = fa;
      pasos.add(PasoSolucion(
        titulo: 'Buscar en la tabla Z',
        formula: 'P(X ≤ a) = P(Z ≤ z)',
        sustitucion: 'P(Z ≤ ${formatear(za, decimales: 2)})',
        valor: formatear(resultado, decimales: 4),
      ));
    case TipoConsulta.mayorOIgual:
      resultado = 1 - fa;
      pasos.add(PasoSolucion(
        titulo: 'Buscar en la tabla Z y restar de 1',
        formula: 'P(X ≥ a) = 1 - P(Z ≤ z)',
        sustitucion: '1 - ${formatear(fa, decimales: 4)}',
        valor: formatear(resultado, decimales: 4),
        explicacion: 'La tabla da el área a la IZQUIERDA de z; la de la derecha es lo que falta para 1.',
      ));
    case TipoConsulta.entre:
      resultado = fb - fa;
      pasos.add(PasoSolucion(
        titulo: 'Restar las dos áreas',
        formula: 'P(a ≤ X ≤ b) = P(Z ≤ zb) - P(Z ≤ za)',
        sustitucion: '${formatear(fb, decimales: 4)} - ${formatear(fa, decimales: 4)}',
        valor: formatear(resultado, decimales: 4),
      ));
    case TipoConsulta.igual:
      resultado = 0; // ya se descartó arriba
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
    ],
    pasos: pasos,
    interpretacion: 'La probabilidad pedida, $textoConsulta, es ${formatear(resultado, decimales: 4)}: '
        'aproximadamente el $porcentaje % de los valores cae en esa zona de la campana.',
    grafica: _grafica(nombre, media, desviacion, consulta),
  );
}

/// La campana con la zona pedida pintada. Se dibuja de μ - 4σ a μ + 4σ
/// (más ancho si la consulta cae afuera), con 20 puntos por cada σ: así las
/// etiquetas del eje (una cada 20 puntos) caen justo en μ, μ ± σ, μ ± 2σ…
DatosGrafica _grafica(String nombre, double media, double desviacion, Consulta consulta) {
  const puntosPorDesviacion = 20;
  final mayorConsultado = consulta.tipo == TipoConsulta.entre ? consulta.b : consulta.a;

  // Cuántas σ hacia cada lado (al menos 4, y una más allá de la consulta).
  final sigmasIzquierda = max(4, ((media - consulta.a) / desviacion).ceil() + 1);
  final sigmasDerecha = max(4, ((mayorConsultado - media) / desviacion).ceil() + 1);
  final paso = desviacion / puntosPorDesviacion;

  final etiquetas = <String>[];
  final alturas = <double>[];
  final resaltadas = <bool>[];

  for (var i = -sigmasIzquierda * puntosPorDesviacion; i <= sigmasDerecha * puntosPorDesviacion; i++) {
    final x = media + i * paso;
    etiquetas.add(formatearCorto(double.parse(x.toStringAsFixed(2))));
    alturas.add(densidadNormal(x, media, desviacion));
    resaltadas.add(consulta.incluye(x));
  }

  return DatosGrafica(
    tipo: TipoGrafica.distribucion,
    titulo: 'Distribución $nombre',
    tituloEjeX: 'x',
    tituloEjeY: 'densidad',
    etiquetas: etiquetas,
    alturas: alturas,
    resaltadas: resaltadas,
    curvaContinua: true,
  );
}

Resultado _error(String nombre, String mensaje) {
  return Resultado(titulo: 'Distribución $nombre', tablas: [], advertencias: [mensaje]);
}
