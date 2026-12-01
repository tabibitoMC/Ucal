// Cómo se muestran los números en las tablas de resultados.

/// Número con decimales fijos. Ejemplo: formatear(3.14159) -> '3.142'
String formatear(double numero, {int decimales = 3}) {
  if (numero.isNaN) {
    return '—';
  }
  if (numero.isInfinite) {
    return '∞';
  }
  return numero.toStringAsFixed(decimales);
}

/// Un número que puede ser entero: 5.0 -> '5', 5.25 -> '5.25'
String formatearValor(double numero) {
  if (numero == numero.roundToDouble()) {
    return numero.toInt().toString();
  }
  return formatear(numero);
}

/// Un número sin ceros de más al final: 9.500 -> '9.5', 17.000 -> '17'.
/// Para marcas de clase y límites, que se leen mejor cortos.
String formatearCorto(double numero) {
  var texto = formatear(numero);
  if (!texto.contains('.')) {
    return texto;
  }
  while (texto.endsWith('0')) {
    texto = texto.substring(0, texto.length - 1);
  }
  if (texto.endsWith('.')) {
    texto = texto.substring(0, texto.length - 1);
  }
  return texto;
}

/// El p-valor se muestra como en SPSS: si es muy pequeño, '< 0.001'.
String formatearPValor(double pValor) {
  if (pValor < 0.001) {
    return '< 0.001';
  }
  return formatear(pValor);
}

/// Texto para la interpretación según el nivel de significancia 0.05.
String describirSignificancia(double pValor) {
  if (pValor < 0.05) {
    return 'es estadísticamente significativa (p ${formatearPValorConSigno(pValor)})';
  }
  return 'NO es estadísticamente significativa (p ${formatearPValorConSigno(pValor)})';
}

String formatearPValorConSigno(double pValor) {
  if (pValor < 0.001) {
    return '< 0.001';
  }
  return '= ${formatear(pValor)}';
}

/// Criterio orientativo que se usa en clase para leer el CV.
String describirCoeficienteDeVariacion(double cv) {
  final texto = formatear(cv, decimales: 1);

  if (cv.isNaN || cv.isInfinite || cv < 0) {
    return 'El CV no se puede interpretar porque la media es 0 o negativa.';
  }
  if (cv <= 15) {
    return 'Con un CV de $texto %, los datos son homogéneos (poca dispersión).';
  }
  if (cv <= 30) {
    return 'Con un CV de $texto %, los datos tienen una dispersión moderada.';
  }
  return 'Con un CV de $texto %, los datos son heterogéneos (mucha dispersión).';
}
