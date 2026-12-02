// Funciones para agrupar y contar datos. Las usan varias gráficas.

import '../modelos/dataset.dart';

/// Cuenta cuántas veces aparece cada valor de una columna (sin celdas vacías).
Map<String, int> contarCategorias(Dataset datos, int columna) {
  final conteo = <String, int>{};

  for (final valor in datos.columnaComoTexto(columna)) {
    conteo[valor] = (conteo[valor] ?? 0) + 1;
  }
  return conteo;
}

/// Las categorías de una columna, ordenadas: "2" antes que "10" (como números)
/// y "Alto" antes que "Bajo" (como texto).
List<String> categoriasOrdenadas(Iterable<String> categorias) {
  final lista = categorias.toList();

  // Si TODAS son números romanos (ciclos I, II…), se ordenan por su valor.
  // Solo si son todas, para que "C" (el lenguaje) no se tome como 100.
  if (lista.isNotEmpty && lista.every((categoria) => valorDeNumeroRomano(categoria) != null)) {
    lista.sort((a, b) => valorDeNumeroRomano(a)!.compareTo(valorDeNumeroRomano(b)!));
    return lista;
  }

  lista.sort(compararCategorias);
  return lista;
}

int compararCategorias(String a, String b) {
  final numeroA = convertirANumero(a);
  final numeroB = convertirANumero(b);

  if (numeroA != null && numeroB != null) {
    return numeroA.compareTo(numeroB);
  }
  return a.compareTo(b);
}

/// Ciclos como "IV" o "IX" valen 4 y 9, para ordenarlos I, III, V, IX… y no
/// alfabéticamente (I, III, IX, V…). Devuelve null si no es un número romano.
/// Solo usa I, V y X: alcanza para ciclos y semestres (hasta XXXIX).
double? valorDeNumeroRomano(String texto) {
  const valores = {'I': 1, 'V': 5, 'X': 10};
  final letras = texto.trim().toUpperCase();
  if (letras.isEmpty || letras.length > 8) {
    return null;
  }

  var total = 0;
  for (var i = 0; i < letras.length; i++) {
    final actual = valores[letras[i]];
    if (actual == null) {
      return null;
    }
    // Si una letra menor va antes que una mayor, se resta: IV = 5 - 1.
    final siguiente = i + 1 < letras.length ? valores[letras[i + 1]] : null;
    if (siguiente != null && actual < siguiente) {
      total -= actual;
    } else {
      total += actual;
    }
  }
  return total.toDouble();
}

/// Reparte los valores numéricos de [columnaValor] según el grupo de
/// [columnaGrupo]. Ejemplo: {'1': [14, 16, 18], '2': [11, 12]}
Map<String, List<double>> valoresPorGrupo(Dataset datos, int columnaValor, int columnaGrupo) {
  final grupos = <String, List<double>>{};

  for (final fila in datos.filas) {
    final grupo = fila[columnaGrupo];
    final valor = convertirANumero(fila[columnaValor]);

    if (grupo.isEmpty || valor == null) {
      continue;
    }

    grupos.putIfAbsent(grupo, () => []);
    grupos[grupo]!.add(valor);
  }
  return grupos;
}
