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

// Asistente Gemini
export 'ia/cliente_gemini.dart';
export 'ia/herramientas.dart';
export 'ia/modo_autollenado.dart';
export 'ia/modo_chat.dart';
export 'ia/modo_consejos.dart';
export 'ia/modo_revision.dart';
