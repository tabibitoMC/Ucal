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

  /// true si hay cambios que todavía no se guardaron en un archivo .ucal.
  bool hayCambiosSinGuardar = false;

  /// true cuando la app se está cerrando: ya no se puede redibujar nada.
  bool _cerrado = false;

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }

  /// Todo cambio a los datos pasa por aquí: marca "sin guardar" y redibuja.
  void _huboUnCambio() {
    if (_cerrado) {
      return; // ej: una celda que se guarda justo cuando se cierra la app
    }
    hayCambiosSinGuardar = true;
    notifyListeners();
  }

  /// Datos nuevos que vienen de importar un Excel/CSV o de Gemini.
  void reemplazarDatos(Dataset nuevos, String nombre) {
    datos.limpiar();
    datos.variables.addAll(nuevos.variables);
    datos.filas.addAll(nuevos.filas);
    nombreArchivo = _sinExtension(nombre);
    celdasResaltadas.clear();
    _huboUnCambio();
  }

  /// Datos que vienen de un proyecto .ucal: no hay nada sin guardar.
  void abrirProyecto(Dataset guardados, String nombre) {
    reemplazarDatos(guardados, nombre);
    resultados.clear();
    hayCambiosSinGuardar = false;
    notifyListeners();
  }

  void marcarComoGuardado(String nombre) {
    nombreArchivo = _sinExtension(nombre);
    hayCambiosSinGuardar = false;
    notifyListeners();
  }

  void nuevoProyecto() {
    datos.limpiar();
    resultados.clear();
    celdasResaltadas.clear();
    nombreArchivo = 'Proyecto sin título';
    hayCambiosSinGuardar = false;
    notifyListeners();
  }

  void escribirCelda(int fila, int columna, String valor) {
    datos.escribirCelda(fila, columna, valor);
    celdasResaltadas.remove('$fila:$columna');
    _huboUnCambio();
  }

  void agregarFila() {
    datos.agregarFilaVacia();
    _huboUnCambio();
  }

  /// Inserta una fila vacía en la posición [fila] (las de abajo bajan una).
  void insertarFila(int fila) {
    datos.asegurarFila(fila);
    final vacia = List<String>.filled(datos.cantidadDeVariables, '', growable: true);
    datos.filas.insert(fila, vacia);
    celdasResaltadas.clear(); // las posiciones cambiaron
    _huboUnCambio();
  }

  void eliminarFila(int fila) {
    if (fila >= datos.cantidadDeFilas) {
      return; // es una de las filas vacías de relleno: no hay nada que borrar
    }
    datos.eliminarFila(fila);
    celdasResaltadas.clear();
    _huboUnCambio();
  }

  /// La variable llega ya armada desde el diálogo "Nueva variable".
  void agregarVariable(Variable variable) {
    datos.agregarVariable(variable);
    _huboUnCambio();
  }

  /// Agrega una variable creada con "Transformar" y llena su columna.
  void agregarColumnaCalculada(Variable variable, ColumnaNueva columna) {
    datos.agregarVariable(variable);
    final indice = datos.variables.length - 1;
    for (var fila = 0; fila < columna.valores.length; fila++) {
      datos.filas[fila][indice] = columna.valores[fila];
    }
    _huboUnCambio();
  }

  void eliminarVariable(int columna) {
    datos.eliminarVariable(columna);
    celdasResaltadas.clear();
    _huboUnCambio();
  }

  /// Llamar después de editar una Variable directamente (nombre, tipo, etc.).
  void avisarCambioDeVariable() {
    _huboUnCambio();
  }

  /// "notas_curso.xlsx" -> "notas_curso"
  String _sinExtension(String nombre) {
    final punto = nombre.lastIndexOf('.');
    if (punto <= 0) {
      return nombre;
    }
    return nombre.substring(0, punto);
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

  /// Resultados que no salen de la tabla (calculadoras de probabilidad y
  /// conteo) también se guardan en el visor, para verlos y exportarlos.
  void agregarResultado(Resultado resultado) {
    resultados.insert(0, resultado);
    notifyListeners();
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
    _huboUnCambio();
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
