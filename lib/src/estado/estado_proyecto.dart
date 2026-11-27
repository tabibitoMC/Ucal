// Estado del proyecto abierto: la tabla de datos, los resultados, el cursor de
// Gemini y las celdas resaltadas por los consejos.
//
// Todas las pantallas leen de aquí. Cuando algo cambia, se llama a
// notifyListeners() y las pantallas se redibujan solas.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';

class EstadoProyecto extends ChangeNotifier {
  final Dataset datos = Dataset();
  final List<Resultado> resultados = [];
  String nombreArchivo = 'Proyecto sin título';

  // Cursor de Gemini (modo autollenado). null = no está escribiendo.
  int? filaCursorIA;
  int? columnaCursorIA;
  String textoEscribiendoIA = '';

  // Celdas que un consejo de Gemini marcó. La llave es "fila:columna".
  final Map<String, Consejo> celdasResaltadas = {};

  // ---------------------------------------------------------------------------
  // Datos
  // ---------------------------------------------------------------------------

  void reemplazarDatos(Dataset nuevos, String nombre) {
    datos.limpiar();
    datos.variables.addAll(nuevos.variables);
    datos.filas.addAll(nuevos.filas);
    nombreArchivo = nombre;
    celdasResaltadas.clear();
    notifyListeners();
  }

  void nuevoProyecto() {
    datos.limpiar();
    resultados.clear();
    celdasResaltadas.clear();
    nombreArchivo = 'Proyecto sin título';
    notifyListeners();
  }

  void escribirCelda(int fila, int columna, String valor) {
    datos.escribirCelda(fila, columna, valor);
    celdasResaltadas.remove('$fila:$columna');
    notifyListeners();
  }

  void agregarFila() {
    datos.agregarFilaVacia();
    notifyListeners();
  }

  /// La variable llega ya armada desde el diálogo "Nueva variable".
  void agregarVariable(Variable variable) {
    datos.agregarVariable(variable);
    notifyListeners();
  }

  void eliminarVariable(int columna) {
    datos.eliminarVariable(columna);
    celdasResaltadas.clear();
    notifyListeners();
  }

  /// Llamar después de editar una Variable directamente (nombre, tipo, etc.).
  void avisarCambioDeVariable() {
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Análisis
  // ---------------------------------------------------------------------------

  Resultado ejecutar(String idAnalisis, List<int> columnas) {
    final resultado = ejecutarAnalisis(idAnalisis, datos, columnas);
    resultados.insert(0, resultado); // el más nuevo primero
    notifyListeners();
    return resultado;
  }

  /// Las gráficas también van al visor de resultados, como en SPSS.
  Resultado generarGraficaNueva(String idGrafica, List<int> columnas) {
    final resultado = generarGrafica(idGrafica, datos, columnas);
    resultados.insert(0, resultado);
    notifyListeners();
    return resultado;
  }

  void eliminarResultado(Resultado resultado) {
    resultados.remove(resultado);
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Cursor de Gemini
  // ---------------------------------------------------------------------------

  void moverCursorIA(int fila, int columna) {
    datos.asegurarFila(fila);
    filaCursorIA = fila;
    columnaCursorIA = columna;
    textoEscribiendoIA = '';
    notifyListeners();
  }

  void escribirLetraIA(String textoParcial) {
    textoEscribiendoIA = textoParcial;
    notifyListeners();
  }

  void ocultarCursorIA() {
    filaCursorIA = null;
    columnaCursorIA = null;
    textoEscribiendoIA = '';
    notifyListeners();
  }

  /// Avisar que Gemini cambió los datos directamente (crear variable, etc.).
  void avisarCambioPorIA() {
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Resaltados de los consejos
  // ---------------------------------------------------------------------------

  void resaltarConsejos(List<Consejo> consejos) {
    celdasResaltadas.clear();

    for (final consejo in consejos) {
      if (!consejo.apuntaACelda) {
        continue;
      }
      final columna = datos.indiceDeVariable(consejo.variable!);
      final filaValida = consejo.fila! >= 0 && consejo.fila! < datos.cantidadDeFilas;

      if (columna != -1 && filaValida) {
        celdasResaltadas['${consejo.fila}:$columna'] = consejo;
      }
    }
    notifyListeners();
  }

  Consejo? consejoDeCelda(int fila, int columna) {
    return celdasResaltadas['$fila:$columna'];
  }

  void limpiarResaltados() {
    celdasResaltadas.clear();
    notifyListeners();
  }
}
