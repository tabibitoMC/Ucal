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
