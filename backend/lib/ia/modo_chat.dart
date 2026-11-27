// Modo Chat: conversación normal con el asistente.
// Guarda el historial para que Gemini recuerde lo que se habló.

import '../modelos/dataset.dart';
import 'cliente_gemini.dart';
import 'prompts/prompt_chat.dart';
import 'texto_dataset.dart';

class ConversacionChat {
  final List<Map<String, dynamic>> _historial = [];

  /// Envía un mensaje. Si [datos] no es null, se adjunta el contexto de la tabla
  /// para que Gemini pueda responder sobre los datos del usuario.
  Future<String> enviar({
    required ClienteGemini cliente,
    required String mensaje,
    Dataset? datos,
  }) async {
    var texto = mensaje;
    if (datos != null && !datos.estaVacio) {
      texto = '$mensaje\n\n[Contexto: tabla actual del usuario]\n${datasetComoTexto(datos)}';
    }

    _historial.add(mensajeDeUsuario(texto));

    try {
      final respuesta = await cliente.generar(
        historial: _historial,
        instrucciones: promptChat,
      );
      _historial.add(respuesta.contenidoOriginal);
      return respuesta.texto;
    } catch (error) {
      // Si falló, quitamos el mensaje para que el historial no quede cojo.
      _historial.removeLast();
      rethrow;
    }
  }

  void reiniciar() {
    _historial.clear();
  }
}
