// Modo Autollenado: Gemini lee un archivo y llena la tabla como un cursor.
//
// El ciclo es:
//   1. Le mandamos el archivo a Gemini.
//   2. Gemini responde con acciones (crear_variable, escribir_fila, ...).
//   3. Por cada acción llamamos a [alRecibirAccion]. La interfaz anima el cursor,
//      aplica la acción y nos devuelve 'ok' o el error.
//   4. Le mandamos a Gemini cómo salió cada acción.
//   5. Repetimos hasta que Gemini responda solo con texto (terminó).

import 'cliente_gemini.dart';
import 'herramientas.dart';
import 'prompts/prompt_autollenado.dart';

/// Lo que la interfaz hace con cada acción. Debe devolver 'ok' o un error.
typedef ManejadorDeAccion = Future<String> Function(AccionIA accion);

/// Para no quedarnos en un ciclo infinito si Gemini se confunde.
const _vueltasMaximas = 40;

/// Archivo a importar. Puede venir como texto (CSV/Excel ya convertido)
/// o como bytes (PDF o imagen, que Gemini lee directamente).
class ArchivoParaIA {
  final String nombre;
  final String? texto;
  final List<int>? bytes;
  final String? tipoMime;

  ArchivoParaIA.comoTexto({required this.nombre, required String this.texto})
      : bytes = null,
        tipoMime = null;

  ArchivoParaIA.comoBytes({
    required this.nombre,
    required List<int> this.bytes,
    required String this.tipoMime,
  }) : texto = null;
}

/// Ejecuta el autollenado completo. Devuelve el resumen final de Gemini.
Future<String> ejecutarAutollenado({
  required ClienteGemini cliente,
  required ArchivoParaIA archivo,
  required ManejadorDeAccion alRecibirAccion,
  String indicacionesDelUsuario = '',
}) async {
  final historial = <Map<String, dynamic>>[
    _primerMensaje(archivo, indicacionesDelUsuario),
  ];

  for (var vuelta = 0; vuelta < _vueltasMaximas; vuelta++) {
    final respuesta = await cliente.generar(
      historial: historial,
      instrucciones: promptAutollenado,
      herramientas: declaracionesDeHerramientas,
    );
    historial.add(respuesta.contenidoOriginal);

    // Sin acciones = Gemini terminó y nos da su resumen.
    if (!respuesta.tieneLlamadas) {
      return respuesta.texto;
    }

    // Ejecutamos las acciones una por una, en orden.
    final resultados = <String>[];
    for (final llamada in respuesta.llamadas) {
      final accion = accionDesdeLlamada(llamada);
      final resultado = await alRecibirAccion(accion);
      resultados.add(resultado);
    }

    historial.add(mensajeConRespuestasDeFunciones(respuesta.llamadas, resultados));
  }

  return 'Se detuvo el autollenado porque tomó demasiados pasos. Revisa la tabla.';
}

Map<String, dynamic> _primerMensaje(ArchivoParaIA archivo, String indicaciones) {
  var pedido = 'Llena la tabla de datos con el archivo "${archivo.nombre}".';
  if (indicaciones.trim().isNotEmpty) {
    pedido += '\nIndicaciones del usuario: $indicaciones';
  }

  if (archivo.texto != null) {
    return mensajeDeUsuario('$pedido\n\nCONTENIDO DEL ARCHIVO:\n${archivo.texto}');
  }
  return mensajeDeUsuarioConArchivo(pedido, archivo.bytes!, archivo.tipoMime!);
}
