# Ucal

Programa de estadística tipo SPSS, para **Windows (.exe)** y **Android (.apk)**, hecho en Flutter.
Calcula con fórmulas exactas, muestra **la solución paso a paso** y trae un asistente **Gemini**
que llena datos, aconseja y revisa (pero nunca calcula).

## Qué hace hoy (v0.1)

- **Vista de datos** y **Vista de variables** (tipo, nivel de medida, etiquetas de valor).
- Importar **CSV** (coma o punto y coma, coma decimal) y **Excel .xlsx**.
- Análisis: **Descriptivos**, **Frecuencias**, **Prueba t independiente** (con Levene y Welch),
  **Correlación de Pearson**. Cada uno con tablas, gráfica, interpretación y pasos.
- Gráficas: histograma, barras, dispersión.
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
│       ├── pantallas/            # inicio, datos, variables, análisis, resultados, ajustes
│       ├── componentes/
│       │   ├── layout/           # barra lateral y barra superior
│       │   ├── comunes/          # tarjetas, estado vacío
│       │   ├── grilla/           # tabla de datos + cursor de Gemini
│       │   ├── graficas/         # histograma, barras, dispersión
│       │   ├── resultados/       # tablas y solución paso a paso
│       │   ├── analisis/         # diálogo para elegir variables
│       │   ├── variables/        # diálogo de etiquetas de valor
│       │   └── asistente/        # globo, panel y los 4 modos
│       ├── estado/               # proyecto, navegación, asistente, clave segura
│       ├── servicios/            # elegir e importar archivos
│       └── tema/                 # colores y tema
│
├── backend/                      ← CEREBRO (Dart puro, sin interfaz)
│   ├── lib/
│   │   ├── modelos/              # Dataset, Variable, Resultado
│   │   ├── estadistica/          # cada análisis + catálogo
│   │   ├── distribuciones/       # t, F, chi², normal → p-valores
│   │   ├── graficas/             # preparar datos de gráficas
│   │   ├── importar/             # CSV y Excel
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
