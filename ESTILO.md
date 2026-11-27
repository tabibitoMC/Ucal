# Guía de estilo de código de Ucal

La meta: **cualquier compañero de la carrera debe poder abrir un archivo y entender qué hace**.
No buscamos el código más corto ni el más "elegante", buscamos el más **claro**.

Eso no significa código tonto: se permite usar lo que el lenguaje ofrece (clases, `switch`,
listas, `async/await`, etc.). Lo que no se permite es esconder la lógica detrás de trucos.

## La regla de oro

> Si para entender una línea hay que "ejecutarla en la cabeza" varias veces, está mal escrita.

### ✅ Así sí

```dart
bool esCobroValido(Map<String, dynamic> cobro) {
  if (cobro['estado'] != 'pendiente') {
    return false;
  }
  if ((cobro['monto'] ?? 0) <= 0) {
    return false;
  }
  return true;
}

Map<String, double> resumirCobrosPorMetodo(List<Map<String, dynamic>> cobros) {
  final totales = <String, double>{};

  for (final cobro in cobros) {
    if (!esCobroValido(cobro)) {
      continue;
    }

    final metodo = cobro['metodo'] ?? 'otro';
    final montoNeto = calcularMontoNeto(cobro['monto'], metodo);
    totales[metodo] = (totales[metodo] ?? 0) + montoNeto;
  }

  return totales;
}
```

### ❌ Así no

```dart
Map<String, double> resumir(Iterable<Cobro> c, Map<String, double> f) =>
    c.where((x) => x.estado == 'pendiente' && x.monto > 0)
     .map((x) => MapEntry(x.metodo, x.monto * (f[x.metodo] ?? 1)))
     .fold({}, (acc, e) => {...acc, e.key: (acc[e.key] ?? 0) + e.value});
```

Hace lo mismo, pero si un cobro sale mal no sabes dónde poner el `print`.

## Reglas concretas

1. **Una función hace una sola cosa.** Si su nombre necesita "y" (`leerYCalcularYGuardar`), sepárala.
2. **Nombres en español y completos.** `calcularVarianza`, no `calcVar` ni `cv`. Variables con
   significado: `sumaDeCuadrados`, no `s2` ni `tmp`.
3. **Bucles `for` normales** en vez de cadenas de `map/where/fold/reduce`. Un `.where()` simple
   está bien; encadenar tres, no.
4. **Una operación por línea.** Si una fórmula es larga, se parte en pasos con nombre:
   ```dart
   final glIguales = nA + nB - 2;
   final varianzaCombinada = ((nA - 1) * varA + (nB - 1) * varB) / glIguales;
   final errorEstandar = sqrt(varianzaCombinada * (1 / nA + 1 / nB));
   ```
5. **Un `if` por regla**, con llaves `{ }` siempre.
6. **Comentarios que dicen PARA QUÉ**, no qué. Mal: `// suma 1`. Bien: `// Gemini cuenta las filas desde 1`.
7. **Cada archivo empieza con un comentario** que explica qué contiene.
8. **Nada de "magia"**: sin generadores de código, sin metaprogramación, sin funciones que
   devuelven funciones que devuelven funciones.

## La excepción permitida

Hay partes que son matemáticamente complejas por naturaleza (por ejemplo
`backend/lib/distribuciones/funciones_especiales.dart`, que calcula p-valores).
Ahí se permite código más denso, **siempre que**:

- el archivo explique al inicio qué hace y de dónde sale el algoritmo,
- esté aislado en su propio archivo,
- tenga pruebas que comparen contra valores conocidos (`backend/test/`).

## Separación frontend / backend

| Carpeta | Contiene | Nunca contiene |
|---|---|---|
| `backend/` | datos, estadística, importar archivos, Gemini | nada de Flutter ni widgets |
| `lib/src/` | pantallas, componentes, colores, estado | cálculos estadísticos |

`backend/` es un paquete Dart aparte: **no puede** importar Flutter aunque quisiera.

## La IA no calcula

Gemini nunca hace cálculos estadísticos. Solo:
1. **Autollenado**: copia datos a la tabla usando herramientas (`escribir_fila`, etc.).
2. **Consejos**: revisa datos y elección de análisis.
3. **Revisión**: audita resultados que Ucal ya calculó.
4. **Chat**: explica conceptos.

Todo número que aparece en un resultado sale de `backend/lib/estadistica/`.
