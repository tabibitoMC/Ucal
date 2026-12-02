// Puerta de entrada del backend.
// La interfaz importa solo este archivo: `import 'package:backend/backend.dart';`

// Modelos
export 'modelos/dataset.dart';
export 'modelos/resultado.dart';
export 'modelos/variable.dart';

// Estadística
export 'estadistica/catalogo.dart';
export 'estadistica/formato.dart';

// Gráficas
export 'graficas/catalogo_graficas.dart';
export 'graficas/graficas_numericas.dart' show sinVariable;
export 'graficas/histograma.dart';

// Importar archivos
export 'importar/detectar_tabla.dart' show ResultadoImportacion, nombreDeVariableValido;
export 'importar/importar_csv.dart';
export 'importar/importar_excel.dart';

// Guardar, abrir y exportar
export 'proyecto/archivo_proyecto.dart';
export 'proyecto/exportar.dart';
export 'proyecto/informe_word.dart';

// Asistente Gemini
export 'ia/cliente_gemini.dart';
export 'ia/herramientas.dart';
export 'ia/modo_autollenado.dart';
export 'ia/modo_chat.dart';
export 'ia/modo_consejos.dart';
export 'ia/modo_revision.dart';

// Calculadoras de probabilidad y conteo (no usan la tabla de datos)
export 'probabilidad/combinatoria.dart';
export 'probabilidad/consulta.dart';
export 'probabilidad/distribucion_normal.dart';
export 'probabilidad/distribuciones_discretas.dart';

// Transformar: calcular variables y agrupar en rangos
export 'transformar/expresion.dart' show funcionesDisponibles;
export 'transformar/transformar.dart';
