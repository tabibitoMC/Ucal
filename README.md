# Ucal

Programa de estadística tipo SPSS, para **Windows (.exe)** y **Android (.apk)**, hecho en Flutter.
Calcula con fórmulas exactas, muestra **la solución paso a paso** y trae un asistente **Gemini**
que llena datos, aconseja y revisa (pero nunca calcula).

## Qué hace hoy (v0.1)

- **Guía integrada**: cada pantalla dice arriba para qué sirve, la primera vez que entras
  aparece un mini tutorial (o con el botón "?"), los campos traen ejemplos en gris
  (ej: `nota_final`) y el Inicio tiene "Primeros pasos" que marca lo que ya hiciste.
- **Vista de datos** y **Vista de variables** (tipo, nivel de medida, etiquetas de valor).
- Importar **CSV** (coma, punto y coma o tabulación) y **Excel .xlsx** con un lector propio que
  entiende archivos "reales": salta títulos y notas de arriba, quita columnas vacías, detecta
  si hay encabezados y te dice qué hizo.
- **Guardar y abrir proyectos** (`.ucal`), **exportar a CSV** y **copiar resultados** para pegar
  en Excel/Word. Atajos Ctrl+S / Ctrl+O.
- Análisis: **Descriptivos** (con CV, IC 95 % y media recortada), **Frecuencias**,
  **Tabla por intervalos** (Sturges, Li, Ls, xi, fi, Fi, hi, Hi y medidas de datos agrupados),
  **Cuartiles, deciles y percentiles**, **Descriptivos por grupo** (comparar con el CV),
  **Prueba t independiente** (con Levene y Welch), **ANOVA de un factor** (con Levene, η² y Bonferroni),
  **Correlación de Pearson**, **Regresión lineal simple** y **Tabla cruzada con Chi-cuadrado**
  (con V de Cramer). Cada uno con tablas, gráfica, interpretación y pasos.
- Los análisis de datos agrupados siguen el método que se enseña en el curso de Estadística
  Descriptiva y se probaron con los datos reales del curso (`backend/test/curso_test.dart`).
- Excel con varias hojas: Ucal pregunta cuál importar.
- **Probabilidad**: calculadoras binomial, Poisson y normal (exactamente, como máximo,
  al menos, entre a y b) con la fórmula sustituida y la gráfica con la zona pintada, y
  **técnicas de conteo** (permutaciones, combinaciones, con repetición y circular).
- **Transformar**: *Calcular variable* con fórmulas como `(p1 + p2) / 2` y
  *Agrupar en rangos* (edades en 17 a 18, 19 a 20… con Sturges, editable).
- **Gemi**, la carita animada del asistente Gemini: respira, parpadea, pone cara de pensar mientras
  trabaja y salta contento al terminar.
- **Exportar a Word**: un informe .docx con todas las tablas, gráficas,
  interpretaciones y soluciones paso a paso.
- **15 tipos de gráficas** (incluye polígono de frecuencias, ojiva, y barras 3D y dispersión 3D que se giran arrastrando) (menú "Gráficas", como el generador de SPSS):
  barras, barras agrupadas, circular, anillo, líneas, histograma con curva normal,
  diagrama de caja (por grupos y con atípicos), barras de medias, dispersión (con recta
  de regresión o coloreada por grupos), Q-Q normal y P-P normal.
- **Asistente Gemini** (globo abajo a la derecha) con 4 modos:
  | Modo | Qué hace |
  |---|---|
  | Autollenar | Lee un Excel/CSV/PDF/foto (incluidas las notas y el texto suelto) y llena la tabla como un cursor |
  | Consejos | Revisa tus datos y te marca en la tabla las celdas sospechosas |
  | Revisión | Audita un análisis ya hecho: ¿era la prueba correcta? ¿falta algo? |
  | Chat | Preguntas de estadística |

## Estructura

```
Ucal/
├── lib/
│   ├── main.dart                 # punto de entrada
│   └── src/                      ← INTERFAZ (Flutter)
│       ├── app.dart
│       ├── pantallas/            # inicio, datos, variables, análisis, gráficas, resultados, ajustes
│       ├── componentes/
│       │   ├── layout/           # barra lateral y barra superior
│       │   ├── comunes/          # tarjetas, estado vacío
│       │   ├── grilla/           # tabla de datos + cursor de Gemini
│       │   ├── graficas/         # un archivo por tipo de gráfica + estilo y leyenda
│       │   ├── resultados/       # tablas y solución paso a paso
│       │   ├── analisis/         # diálogo para elegir variables
│       │   ├── variables/        # diálogos de nueva variable y etiquetas de valor
│       │   ├── guia/             # descripción de pantalla, tutorial, pregunta de ejemplo
│       │   └── asistente/        # globo, panel y los 4 modos
│       ├── estado/               # proyecto, navegación, asistente, guía, clave segura
│       ├── guia/                 # TODOS los textos de ayuda y tutoriales (textos_guia.dart)
│       ├── servicios/            # elegir e importar archivos
│       └── tema/                 # colores y tema
│
├── backend/                      ← CEREBRO (Dart puro, sin interfaz)
│   ├── lib/
│   │   ├── modelos/              # Dataset, Variable, Resultado
│   │   ├── estadistica/          # cada análisis + catálogo
│   │   ├── distribuciones/       # t, F, chi², normal → p-valores
│   │   ├── graficas/             # datos de cada gráfica + catálogo de gráficas
│   │   ├── importar/             # lector de Excel propio, CSV y detección de la tabla
│   │   ├── proyecto/             # guardar/abrir .ucal y exportar
│   │   └── ia/                   # cliente Gemini, herramientas, 4 modos, prompts
│   └── test/                     # resultados comparados contra scipy
│
├── android/  windows/            # generados por Flutter
├── ESTILO.md                     # cómo escribimos código aquí
└── pubspec.yaml
```

## Cómo compilar

Necesitas: [Flutter](https://docs.flutter.dev/get-started/install/windows) (3.50 o más nuevo),
**Visual Studio 2022** con "Desarrollo para el escritorio con C++" (para el .exe) y
**Android Studio** (para el .apk).

```bash
flutter pub get

# Probar mientras programas
flutter run -d windows

# Generar instaladores
flutter build windows      # → build/windows/x64/runner/Release/ucal.exe
flutter build apk          # → build/app/outputs/flutter-apk/app-release.apk
```

## Pruebas

```bash
cd backend && dart test     # estadística (comparada contra scipy) e importación
cd .. && flutter test       # interfaz
flutter analyze             # revisión de código
```

## La clave de Gemini

**No está en el repo y nunca debe estarlo.** La primera vez que abres Ucal, te la pide y la
guarda cifrada en el dispositivo (Windows: DPAPI · Android: Keystore). Se puede cambiar o
borrar en **Ajustes**. Consíguela gratis en [Google AI Studio](https://aistudio.google.com).

El modelo por defecto es `gemini-3.5-flash-lite` (rápido y con más uso gratis). En Ajustes
puedes cambiar a uno más potente.

## Agregar un análisis nuevo

1. Crea `backend/lib/estadistica/mi_analisis.dart` con una función que devuelva un `Resultado`.
2. Regístralo en `backend/lib/estadistica/catalogo.dart` (nombre, descripción, variables que pide).
3. Agrega un test en `backend/test/` con valores calculados en scipy, R o SPSS.

La interfaz lo muestra sola: no hay que tocar ninguna pantalla.

Con las gráficas es igual: función en `backend/lib/graficas/`, registro en
`catalogo_graficas.dart` y, si es un tipo de dibujo nuevo, un widget en
`lib/src/componentes/graficas/` y una línea en `grafica_resultado.dart`.
