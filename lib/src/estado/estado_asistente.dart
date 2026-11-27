// Estado del asistente Gemini: la clave, el modo activo y lo que muestra cada modo.
//
// Aquí vive la parte "teatral" del autollenado: el backend nos entrega cada
// acción de Gemini y nosotros la animamos (mover el cursor y teclear letra por
// letra) antes de aplicarla.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';

import '../servicios/archivos.dart';
import 'almacen_clave.dart';
import 'estado_proyecto.dart';

enum ModoAsistente { chat, autollenado, consejos, revision }

enum VelocidadCursor { normal, rapida, instantanea }

class MensajeChat {
  final String texto;
  final bool esDelUsuario;

  MensajeChat(this.texto, {required this.esDelUsuario});
}

/// Se lanza cuando el usuario pulsa "Detener" en medio del autollenado.
class AutollenadoDetenido implements Exception {}

class EstadoAsistente extends ChangeNotifier {
  // Ajustes
  String? claveApi;
  String modelo = modeloPorDefecto;
  VelocidadCursor velocidad = VelocidadCursor.normal;
  bool ajustesCargados = false;

  // Estado general
  ModoAsistente modo = ModoAsistente.chat;
  bool ocupado = false;
  String? error;

  // Modo chat
  final ConversacionChat _conversacion = ConversacionChat();
  final List<MensajeChat> mensajes = [];

  // Modo autollenado
  final List<String> bitacora = []; // lo que Gemini va haciendo, en texto
  bool _detenerPedido = false;

  // Modo consejos
  RespuestaConsejos? consejos;

  // Modo revisión
  Revision? revision;
  Resultado? resultadoRevisado;

  bool get tieneClave => claveApi != null && claveApi!.isNotEmpty;

  ClienteGemini get _cliente => ClienteGemini(claveApi: claveApi!, modelo: modelo);

  // ---------------------------------------------------------------------------
  // Ajustes
  // ---------------------------------------------------------------------------

  Future<void> cargarAjustes() async {
    claveApi = await AlmacenClave.leerClave();
    modelo = await AlmacenClave.leerModelo() ?? modeloPorDefecto;
    ajustesCargados = true;
    notifyListeners();
  }

  Future<void> guardarClave(String clave) async {
    await AlmacenClave.guardarClave(clave);
    claveApi = clave.trim();
    notifyListeners();
  }

  Future<void> borrarClave() async {
    await AlmacenClave.borrarClave();
    claveApi = null;
    notifyListeners();
  }

  Future<void> cambiarModelo(String nuevoModelo) async {
    await AlmacenClave.guardarModelo(nuevoModelo);
    modelo = nuevoModelo;
    notifyListeners();
  }

  void cambiarVelocidad(VelocidadCursor nueva) {
    velocidad = nueva;
    notifyListeners();
  }

  void cambiarModo(ModoAsistente nuevo) {
    modo = nuevo;
    error = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Modo chat
  // ---------------------------------------------------------------------------

  Future<void> enviarChat(String texto, EstadoProyecto proyecto) async {
    if (texto.trim().isEmpty || !tieneClave) {
      return;
    }

    mensajes.add(MensajeChat(texto, esDelUsuario: true));
    _empezar();

    try {
      final respuesta = await _conversacion.enviar(
        cliente: _cliente,
        mensaje: texto,
        datos: proyecto.datos,
      );
      mensajes.add(MensajeChat(respuesta, esDelUsuario: false));
    } catch (e) {
      error = '$e';
    }
    _terminar();
  }

  void reiniciarChat() {
    _conversacion.reiniciar();
    mensajes.clear();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Modo autollenado
  // ---------------------------------------------------------------------------

  Future<void> autollenar(
    ArchivoElegido archivo,
    EstadoProyecto proyecto, {
    String indicaciones = '',
  }) async {
    if (!tieneClave) {
      return;
    }

    bitacora.clear();
    bitacora.add('📄 Leyendo "${archivo.nombre}"...');
    _detenerPedido = false;
    _empezar();

    // Empezamos con la tabla limpia: Gemini la arma desde cero.
    proyecto.reemplazarDatos(Dataset(), archivo.nombre);

    try {
      final resumen = await ejecutarAutollenado(
        cliente: _cliente,
        archivo: prepararParaIA(archivo),
        indicacionesDelUsuario: indicaciones,
        alRecibirAccion: (accion) => _animarYAplicar(accion, proyecto),
      );
      bitacora.add('✅ $resumen');
    } on AutollenadoDetenido {
      bitacora.add('⏹ Detenido por el usuario.');
    } catch (e) {
      error = '$e';
    }

    proyecto.ocultarCursorIA();
    _terminar();
  }

  void detenerAutollenado() {
    _detenerPedido = true;
  }

  /// Recibe una acción de Gemini, la anima en la tabla y la aplica.
  Future<String> _animarYAplicar(AccionIA accion, EstadoProyecto proyecto) async {
    if (_detenerPedido) {
      throw AutollenadoDetenido();
    }

    final datos = proyecto.datos;

    switch (accion) {
      case AccionCrearVariable():
        bitacora.add('➕ Variable "${accion.variable.nombre}"');
        notifyListeners();
        await _esperar(_pausaEntreCeldas);

      case AccionEtiquetarValor():
        bitacora.add('🏷 ${accion.variable}: ${accion.valor} = ${accion.etiqueta}');
        notifyListeners();

      case AccionEscribirFila():
        // Solo animamos si la fila es válida; si no, el backend devuelve el error.
        final filaValida = accion.fila >= 0 && accion.valores.length == datos.cantidadDeVariables;
        if (filaValida) {
          for (var columna = 0; columna < accion.valores.length; columna++) {
            await _teclearEnCelda(proyecto, accion.fila, columna, accion.valores[columna]);
          }
        }

      case AccionEscribirCelda():
        final columna = datos.indiceDeVariable(accion.variable);
        if (columna != -1 && accion.fila >= 0) {
          await _teclearEnCelda(proyecto, accion.fila, columna, accion.valor);
        }
        bitacora.add('✏️ Corrigió fila ${accion.fila + 1}, ${accion.variable}');

      case AccionComentario():
        bitacora.add('💬 ${accion.texto}');
        notifyListeners();

      case AccionDesconocida():
        break;
    }

    // El backend valida y aplica (para filas ya tecleadas solo confirma).
    final resultado = aplicarAccion(datos, accion);
    proyecto.avisarCambioPorIA();

    if (resultado != 'ok') {
      bitacora.add('⚠️ $resultado');
      notifyListeners();
    }
    return resultado;
  }

  /// Mueve el cursor a la celda y escribe el valor letra por letra.
  Future<void> _teclearEnCelda(EstadoProyecto proyecto, int fila, int columna, String valor) async {
    if (_detenerPedido) {
      throw AutollenadoDetenido();
    }

    proyecto.moverCursorIA(fila, columna);
    await _esperar(_pausaEntreCeldas);

    for (var letra = 1; letra <= valor.length; letra++) {
      proyecto.escribirLetraIA(valor.substring(0, letra));
      await _esperar(_pausaEntreLetras);
    }

    proyecto.escribirCelda(fila, columna, valor);
  }

  Duration get _pausaEntreLetras {
    switch (velocidad) {
      case VelocidadCursor.normal:
        return const Duration(milliseconds: 45);
      case VelocidadCursor.rapida:
        return const Duration(milliseconds: 8);
      case VelocidadCursor.instantanea:
        return Duration.zero;
    }
  }

  Duration get _pausaEntreCeldas {
    switch (velocidad) {
      case VelocidadCursor.normal:
        return const Duration(milliseconds: 140);
      case VelocidadCursor.rapida:
        return const Duration(milliseconds: 25);
      case VelocidadCursor.instantanea:
        return Duration.zero;
    }
  }

  Future<void> _esperar(Duration duracion) async {
    if (duracion > Duration.zero) {
      await Future.delayed(duracion);
    }
  }

  // ---------------------------------------------------------------------------
  // Modo consejos
  // ---------------------------------------------------------------------------

  Future<void> pedirConsejosDeDatos(EstadoProyecto proyecto, String queQuiereHacer) async {
    if (!tieneClave) {
      return;
    }

    consejos = null;
    _empezar();

    try {
      consejos = await pedirConsejos(
        cliente: _cliente,
        datos: proyecto.datos,
        queQuiereHacer: queQuiereHacer,
      );
      proyecto.resaltarConsejos(consejos!.consejos);
    } catch (e) {
      error = '$e';
    }
    _terminar();
  }

  // ---------------------------------------------------------------------------
  // Modo revisión
  // ---------------------------------------------------------------------------

  Future<void> revisar(EstadoProyecto proyecto, Resultado resultado) async {
    if (!tieneClave) {
      return;
    }

    revision = null;
    resultadoRevisado = resultado;
    _empezar();

    try {
      revision = await revisarResultado(
        cliente: _cliente,
        datos: proyecto.datos,
        resultado: resultado,
      );
    } catch (e) {
      error = '$e';
    }
    _terminar();
  }

  // ---------------------------------------------------------------------------

  void _empezar() {
    ocupado = true;
    error = null;
    notifyListeners();
  }

  void _terminar() {
    ocupado = false;
    notifyListeners();
  }
}
