// Todos los textos de ayuda de Ucal en un solo lugar.
//
// - descripcion: la frase corta que se ve arriba de cada pantalla.
// - pasos: el mini tutorial que aparece la primera vez que entras
//   (y cuando tocas el botón "?" de la barra superior).
//
// Si algo de la app confunde, este es el archivo para mejorar la explicación.

import 'package:material_ui/material_ui.dart';

import '../estado/estado_navegacion.dart';

class PasoGuia {
  final IconData icono;
  final String titulo;
  final String texto;

  const PasoGuia(this.icono, this.titulo, this.texto);
}

class GuiaPantalla {
  final String descripcion;
  final List<PasoGuia> pasos;

  const GuiaPantalla({required this.descripcion, required this.pasos});
}

const guiasDePantallas = {
  Pagina.inicio: GuiaPantalla(
    descripcion: 'Tu resumen. Sigue los "Primeros pasos" de abajo si es tu primera vez.',
    pasos: [
      PasoGuia(
        Icons.waving_hand_outlined,
        'Bienvenido a Ucal',
        'Ucal es como SPSS: pones tus datos en una tabla, eliges un análisis o una gráfica '
            'y te da los resultados con la solución paso a paso.',
      ),
      PasoGuia(
        Icons.route_outlined,
        'El camino siempre es el mismo',
        '1. Datos: pones o importas tu tabla.\n'
            '2. Variables: dices qué significa cada columna.\n'
            '3. Estadísticas o Gráficas: eliges qué calcular.\n'
            '4. Resultados: lees tablas, gráficas e interpretación.\n\n'
            'El menú de la izquierda está ordenado en ese mismo orden.',
      ),
      PasoGuia(
        Icons.auto_awesome,
        'Gemini te ayuda',
        'El botón morado de abajo a la derecha es el asistente. Puede llenar la tabla '
            'desde un Excel, PDF o foto, revisar tus datos y explicarte los resultados.',
      ),
      PasoGuia(
        Icons.save_outlined,
        'Guarda tu trabajo',
        'Arriba, junto al título, está el menú Archivo: guardar y abrir proyectos (.ucal), '
            'importar Excel/CSV y exportar tus datos. En PC también funcionan Ctrl+S y Ctrl+O.\n'
            'Si dice "• sin guardar", tienes cambios que se perderían al cerrar.',
      ),
      PasoGuia(
        Icons.help_outline,
        '¿Te perdiste?',
        'Cada pantalla tiene arriba una frase que dice para qué sirve. Y el botón "?" '
            'de la barra superior vuelve a abrir esta guía cuando quieras.',
      ),
    ],
  ),

  Pagina.datos: GuiaPantalla(
    descripcion: 'Aquí van tus datos: cada fila es un caso (una persona, un alumno…) '
        'y cada columna una variable (edad, nota…). Toca una celda para escribir.',
    pasos: [
      PasoGuia(
        Icons.grid_on_outlined,
        'Filas y columnas',
        'Cada FILA es un caso: un alumno, un paciente, una encuesta.\n'
            'Cada COLUMNA es una variable: algo que mediste, como edad, nota o sexo.\n\n'
            'Ejemplo: si encuestaste a 30 alumnos sobre edad y nota, tendrás 30 filas y 2 columnas.',
      ),
      PasoGuia(
        Icons.upload_file,
        'Tres formas de llenar la tabla',
        '• Importar: si ya tienes un Excel o CSV ordenado (primera fila = nombres).\n'
            '• Autollenar con Gemini: si tu archivo está desordenado, es un PDF o una foto.\n'
            '• A mano: crea una variable y escribe en las celdas.',
      ),
      PasoGuia(
        Icons.keyboard_return,
        'Escribir es como en Excel',
        'Toca una celda, escribe y presiona Enter: se guarda y baja a la siguiente fila. '
            'Si tocas otra celda también se guarda; Escape cancela.\n'
            'Para decimales puedes usar punto o coma (15.5 o 15,5).\n'
            'Toca el número de una fila para insertar o eliminar filas.',
      ),
      PasoGuia(
        Icons.tag,
        'Usa números para las categorías',
        'Para cosas como sexo o turno, lo normal es escribir códigos: 1 = Hombre, 2 = Mujer. '
            'Luego en "Vista de variables" dices qué significa cada código.',
      ),
      PasoGuia(
        Icons.functions,
        'Transformar',
        '"Calcular variable" crea una columna con una fórmula, ej: (p1 + p2) / 2.\n'
            '"Agrupar en rangos" convierte números en grupos, ej: edades en 17 a 18, 19 a 20…',
      ),
    ],
  ),

  Pagina.variables: GuiaPantalla(
    descripcion: 'Aquí describes cada columna: su nombre, qué significa y cómo se mide. '
        'Así Ucal sabe qué análisis tienen sentido.',
    pasos: [
      PasoGuia(
        Icons.badge_outlined,
        'Nombre y etiqueta',
        'Nombre: corto y sin espacios (ej: nota_final).\n'
            'Etiqueta: la descripción completa que sale en tablas y gráficas '
            '(ej: "Nota del examen final").',
      ),
      PasoGuia(
        Icons.straighten,
        'Nivel de medida (lo más importante)',
        '• Nominal: categorías sin orden. Ej: sexo, carrera, distrito.\n'
            '• Ordinal: categorías con orden. Ej: satisfacción del 1 al 5.\n'
            '• Escala: números que se pueden medir y promediar. Ej: edad, nota, peso.',
      ),
      PasoGuia(
        Icons.label_outline,
        'Valores (etiquetas de los códigos)',
        'Si en la columna "sexo" escribiste 1 y 2, aquí dices que 1 = Hombre y 2 = Mujer. '
            'Así en los resultados verás "Hombre" en vez de "1".',
      ),
    ],
  ),

  Pagina.analisis: GuiaPantalla(
    descripcion: 'Elige qué quieres calcular. Cada opción trae una pregunta de ejemplo '
        'para que sepas cuándo usarla.',
    pasos: [
      PasoGuia(
        Icons.functions,
        'Elige según tu pregunta',
        '• "¿Cómo son mis datos?": Descriptivos o Frecuencias.\n'
            '• "¿Hay diferencia entre 2 grupos?": Prueba t.\n'
            '• "¿Y entre 3 o más grupos?": ANOVA.\n'
            '• "¿Una variable sube cuando la otra sube?": Correlación.\n'
            '• "¿Dos categorías están relacionadas?" (ej: carrera y sexo): Chi-cuadrado.',
      ),
      PasoGuia(
        Icons.checklist,
        'Luego eliges las variables',
        'Al tocar una opción se abre una ventana que te pide las variables. '
            'Solo te muestra las que sirven para ese análisis.',
      ),
      PasoGuia(
        Icons.school_outlined,
        'Con solución paso a paso',
        'Cada resultado trae las fórmulas con tus números reemplazados, '
            'para que entiendas de dónde sale cada valor.',
      ),
    ],
  ),

  Pagina.graficas: GuiaPantalla(
    descripcion: 'Elige un tipo de gráfica y luego las variables. La gráfica aparece en Resultados.',
    pasos: [
      PasoGuia(
        Icons.pie_chart_outline,
        'Categorías',
        'Para variables nominales u ordinales (sexo, carrera, satisfacción): '
            'barras, circular, anillo o líneas.',
      ),
      PasoGuia(
        Icons.equalizer,
        'Distribución',
        'Para variables numéricas (nota, edad): el histograma muestra la forma, '
            'el diagrama de caja muestra cuartiles y valores atípicos.',
      ),
      PasoGuia(
        Icons.scatter_plot_outlined,
        'Relación y normalidad',
        'Dispersión: ¿dos variables numéricas van juntas?\n'
            'Q-Q y P-P: ¿mis datos son normales? (los puntos deben seguir la diagonal).',
      ),
      PasoGuia(
        Icons.view_in_ar_outlined,
        '3D',
        'Barras 3D y Dispersión 3D, como en SPSS. Arrástralas con el dedo o el ratón '
            'para girarlas; doble toque vuelve a la vista inicial.',
      ),
    ],
  ),

  Pagina.probabilidad: GuiaPantalla(
    descripcion: 'Calculadoras para los ejercicios de probabilidad: no necesitan tabla de datos. '
        'Elige la distribución, escribe los datos del problema y pide la probabilidad.',
    pasos: [
      PasoGuia(
        Icons.help_center_outlined,
        '¿Binomial, Poisson o normal?',
        'Binomial: cuentas éxitos en un número FIJO de intentos (n).\n'
            'Poisson: cuentas sucesos en un intervalo de tiempo o espacio, con un promedio (λ).\n'
            'Normal: la variable es una medida continua (peso, nota, tiempo) con media y desviación.',
      ),
      PasoGuia(
        Icons.rule,
        'Elige qué probabilidad quieres',
        '"Exactamente" es P(X = a), "como máximo" es P(X ≤ a), "al menos" es P(X ≥ a). '
            '"Más de 3" en un conteo es "al menos 4".',
      ),
      PasoGuia(
        Icons.school_outlined,
        'Solución y gráfica',
        'Cada cálculo muestra la fórmula con tus números y la gráfica con la zona pedida '
            'pintada. También queda guardado en Resultados.',
      ),
    ],
  ),

  Pagina.resultados: GuiaPantalla(
    descripcion: 'Aquí aparece todo lo que calculas, lo más nuevo arriba. '
        'Lee la interpretación en el recuadro verde.',
    pasos: [
      PasoGuia(
        Icons.table_chart_outlined,
        'Cómo leer un resultado',
        '1. Los avisos amarillos (si hay): cosas a tener en cuenta.\n'
            '2. Las tablas: los números.\n'
            '3. La gráfica.\n'
            '4. El recuadro verde: qué significa todo en palabras.',
      ),
      PasoGuia(
        Icons.school_outlined,
        'Solución paso a paso',
        'Toca "Ver solución paso a paso" para ver cada fórmula con tus datos. '
            'Ideal para estudiar o para tu informe.',
      ),
      PasoGuia(
        Icons.fact_check_outlined,
        'Revisar con Gemini',
        'Si no estás seguro de haber elegido bien el análisis, toca "Revisar con Gemini": '
            'te dirá si es correcto, mejorable o si falta algo.',
      ),
      PasoGuia(
        Icons.description_outlined,
        'Exportar a Word',
        'El botón "Exportar a Word" arma un documento con todos los resultados: tablas, '
            'gráficas, interpretación y solución paso a paso. Desde Word lo puedes guardar como PDF.',
      ),
    ],
  ),

  Pagina.ajustes: GuiaPantalla(
    descripcion: 'Tu clave de Gemini, el modelo de IA y opciones del proyecto.',
    pasos: [
      PasoGuia(
        Icons.vpn_key_outlined,
        'Clave de Gemini',
        'La clave se guarda cifrada solo en este dispositivo. Sin clave, Ucal funciona '
            'igual pero sin el asistente.',
      ),
    ],
  ),
};

// -----------------------------------------------------------------------------
// Explicaciones del tipo y nivel de medida (se usan en varios lugares)
// -----------------------------------------------------------------------------

class ExplicacionOpcion {
  final String nombre;
  final String descripcion;
  final String ejemplo;

  const ExplicacionOpcion(this.nombre, this.descripcion, this.ejemplo);
}

const explicacionesDeNivel = {
  'nominal': ExplicacionOpcion('Nominal', 'Categorías sin orden', 'sexo, carrera, distrito'),
  'ordinal': ExplicacionOpcion('Ordinal', 'Categorías con orden', 'satisfacción 1–5, nivel A/B/C'),
  'escala': ExplicacionOpcion('Escala', 'Números que se miden y promedian', 'edad, nota, peso, sueldo'),
};

const explicacionesDeTipo = {
  'numerica': ExplicacionOpcion('Número', 'Valores numéricos (también códigos 1, 2, 3)', '15, 20.5, 1'),
  'texto': ExplicacionOpcion('Texto', 'Palabras que no se pueden promediar', 'nombres, comentarios'),
};

// ---------------------------------------------------------------------------
// Calculadoras de la pantalla Probabilidad: cuándo usar cada una y un
// problema de ejemplo (con los mismos números que trae el formulario).
// ---------------------------------------------------------------------------

class AyudaCalculadora {
  final String cuandoUsarla;
  final String ejemplo;

  const AyudaCalculadora(this.cuandoUsarla, this.ejemplo);
}

const ayudaBinomial = AyudaCalculadora(
  'Hay n intentos independientes, cada uno con dos resultados (éxito o fracaso) '
      'y la misma probabilidad p de éxito. X = cuántos éxitos.',
  'El 5 % de los focos sale defectuoso. Si se revisan 10, ¿cuál es la probabilidad '
      'de que exactamente 2 sean defectuosos?',
);

const ayudaPoisson = AyudaCalculadora(
  'Se cuentan sucesos que ocurren al azar en un intervalo (de tiempo, de espacio…) '
      'y se conoce el promedio λ. X = cuántos sucesos.',
  'A una agencia llegan en promedio 2.5 clientes por minuto. ¿Cuál es la probabilidad '
      'de que en un minuto lleguen al menos 5?',
);

const ayudaNormal = AyudaCalculadora(
  'La variable es una medida continua (nota, peso, tiempo) con forma de campana, '
      'media μ y desviación estándar σ.',
  'Las notas tienen media 70 y desviación 8. ¿Qué proporción de estudiantes '
      'saca 80 o menos?',
);

const ayudaConteo = AyudaCalculadora(
  'Para contar de cuántas formas se puede elegir u ordenar. Pregúntate: '
      '¿importa el orden? ¿se puede repetir?',
  '¿De cuántas formas se puede elegir presidente, secretario y tesorero entre 10 personas?',
);

// ---------------------------------------------------------------------------
// Transformar (botones de la Vista de datos)
// ---------------------------------------------------------------------------

const ayudaCalcularVariable =
    'Crea una columna nueva con una cuenta que usa las demás. Toca una variable o un signo '
    'para agregarlo a la fórmula. Si en una fila falta un dato, esa celda queda vacía.';

const ayudaAgruparEnRangos =
    'Convierte números en grupos, por ejemplo edades en "17 a 18", "19 a 20"… Los rangos '
    'vienen calculados con Sturges (como la Tabla por intervalos); puedes cambiarlos.';
