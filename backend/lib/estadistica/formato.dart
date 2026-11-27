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
