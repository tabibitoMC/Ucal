// Cliente para hablar con la API de Gemini por HTTP.
//
// Usamos la API REST directamente (sin SDK) para que se vea claro qué se envía
// y qué se recibe. Todo es JSON:
//
//   Enviamos:  { contents: [mensajes...], tools: [...], systemInstruction: ... }
//   Recibimos: { candidates: [ { content: { parts: [texto o llamadas] } } ] }
//
// La clave NUNCA se guarda aquí: la interfaz la pide al usuario la primera vez,
// la guarda en el almacenamiento seguro del sistema y nos la pasa.

import 'dart:convert';

import 'package:http/http.dart' as http;

// Flash-Lite es rápido, tiene más uso gratis y alcanza para los 4 modos.
// Los otros son más inteligentes pero a veces están saturados (error 503).
const modeloPorDefecto = 'gemini-3.5-flash-lite';

const modelosDisponibles = [
  'gemini-3.5-flash-lite',
  'gemini-3.6-flash',
  'gemini-3.8-flash',
];

/// Una función que Gemini decidió llamar. Ejemplo:
///   nombre:     'escribir_celda'
///   argumentos: {'fila': 3, 'variable': 'edad', 'valor': '21'}
class LlamadaFuncion {
  final String nombre;
  final Map<String, dynamic> argumentos;

  LlamadaFuncion(this.nombre, this.argumentos);
}

class RespuestaGemini {
  final String texto;
  final List<LlamadaFuncion> llamadas;

  /// El mensaje del modelo tal cual llegó. Hay que devolverlo completo en el
  /// historial porque los modelos Gemini 3 incluyen una "firma de pensamiento"
  /// que deben recibir de vuelta en la siguiente vuelta.
  final Map<String, dynamic> contenidoOriginal;

  RespuestaGemini({
    required this.texto,
    required this.llamadas,
    required this.contenidoOriginal,
  });

  bool get tieneLlamadas => llamadas.isNotEmpty;
}

class ErrorGemini implements Exception {
  final String mensaje;
  ErrorGemini(this.mensaje);

  @override
  String toString() => mensaje;
}

class ClienteGemini {
  final String claveApi;
  final String modelo;

  ClienteGemini({required this.claveApi, this.modelo = modeloPorDefecto});

  /// Envía una conversación a Gemini y devuelve su respuesta.
  ///
  /// [historial]        mensajes anteriores (ver funciones de ayuda abajo).
  /// [instrucciones]    el "prompt de sistema": quién es y qué reglas sigue.
  /// [herramientas]     funciones que Gemini puede llamar (modo autollenado).
  /// [esquemaRespuesta] si se da, Gemini responde JSON con esa forma.
  Future<RespuestaGemini> generar({
    required List<Map<String, dynamic>> historial,
    String? instrucciones,
    List<Map<String, dynamic>>? herramientas,
    Map<String, dynamic>? esquemaRespuesta,
  }) async {
    final cuerpo = <String, dynamic>{
      'contents': historial,
    };

    if (instrucciones != null) {
      cuerpo['systemInstruction'] = {
        'parts': [
          {'text': instrucciones},
        ],
      };
    }

    if (herramientas != null) {
      cuerpo['tools'] = [
        {'functionDeclarations': herramientas},
      ];
    }

    if (esquemaRespuesta != null) {
      cuerpo['generationConfig'] = {
        'responseMimeType': 'application/json',
        'responseSchema': esquemaRespuesta,
      };
    }

    final direccion = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelo:generateContent',
    );

    final respuesta = await _enviarConReintentos(direccion, jsonEncode(cuerpo));
    return _leerRespuesta(jsonDecode(respuesta.body));
  }

  /// Envía la petición. Si Gemini está saturado (503) o se pasó el límite por
  /// minuto (429), espera un poco y vuelve a intentar: 2 s, 4 s y 8 s.
  Future<http.Response> _enviarConReintentos(Uri direccion, String cuerpoJson) async {
    const esperas = [2, 4, 8];

    for (var intento = 0; ; intento++) {
      final http.Response respuesta;
      try {
        respuesta = await http.post(
          direccion,
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': claveApi,
          },
          body: cuerpoJson,
        );
      } catch (error) {
        throw ErrorGemini('No hay conexión con Gemini. Revisa tu internet.');
      }

      if (respuesta.statusCode == 200) {
        return respuesta;
      }

      final esTemporal = respuesta.statusCode == 503 || respuesta.statusCode == 429;
      final quedanIntentos = intento < esperas.length;

      if (!esTemporal || !quedanIntentos) {
        throw ErrorGemini(_explicarError(respuesta));
      }

      await Future.delayed(Duration(seconds: esperas[intento]));
    }
  }

  /// Saca el texto y las llamadas a funciones de la respuesta JSON.
  RespuestaGemini _leerRespuesta(Map<String, dynamic> json) {
    final candidatos = json['candidates'] as List?;
    if (candidatos == null || candidatos.isEmpty) {
      throw ErrorGemini('Gemini no devolvió ninguna respuesta (puede haber sido bloqueada).');
    }

    final contenido = (candidatos.first['content'] ?? {}) as Map<String, dynamic>;
    final partes = (contenido['parts'] ?? []) as List;

    final texto = StringBuffer();
    final llamadas = <LlamadaFuncion>[];

    for (final parte in partes) {
      if (parte['text'] != null && parte['thought'] != true) {
        texto.write(parte['text']);
      }

      final llamada = parte['functionCall'];
      if (llamada != null) {
        final argumentos = Map<String, dynamic>.from(llamada['args'] ?? {});
        llamadas.add(LlamadaFuncion(llamada['name'], argumentos));
      }
    }

    return RespuestaGemini(
      texto: texto.toString().trim(),
      llamadas: llamadas,
      contenidoOriginal: {'role': 'model', 'parts': partes},
    );
  }

  String _explicarError(http.Response respuesta) {
    if (respuesta.statusCode == 400 && respuesta.body.contains('API_KEY')) {
      return 'La clave de Gemini no es válida. Cámbiala en Ajustes.';
    }
    if (respuesta.statusCode == 403) {
      return 'La clave de Gemini no tiene permiso. Revísala en Google AI Studio.';
    }
    if (respuesta.statusCode == 404) {
      return 'El modelo "$modelo" no existe. Elige otro en Ajustes.';
    }
    if (respuesta.statusCode == 429) {
      return 'Se alcanzó el límite de uso de Gemini. Espera un momento e intenta otra vez.';
    }
    if (respuesta.statusCode == 503) {
      return 'Gemini está saturado en este momento. Intenta en unos minutos o elige otro modelo en Ajustes.';
    }
    return 'Error de Gemini (${respuesta.statusCode}).';
  }
}

// -----------------------------------------------------------------------------
// Funciones de ayuda para armar mensajes del historial
// -----------------------------------------------------------------------------

Map<String, dynamic> mensajeDeUsuario(String texto) {
  return {
    'role': 'user',
    'parts': [
      {'text': texto},
    ],
  };
}

/// Mensaje con un archivo adjunto (por ejemplo un PDF). Gemini lo lee directo.
Map<String, dynamic> mensajeDeUsuarioConArchivo(
  String texto,
  List<int> bytes,
  String tipoMime,
) {
  return {
    'role': 'user',
    'parts': [
      {
        'inlineData': {
          'mimeType': tipoMime,
          'data': base64Encode(bytes),
        },
      },
      {'text': texto},
    ],
  };
}

/// Después de ejecutar las funciones, se le cuenta a Gemini cómo salió cada una.
Map<String, dynamic> mensajeConRespuestasDeFunciones(
  List<LlamadaFuncion> llamadas,
  List<String> resultados,
) {
  final partes = <Map<String, dynamic>>[];

  for (var i = 0; i < llamadas.length; i++) {
    partes.add({
      'functionResponse': {
        'name': llamadas[i].nombre,
        'response': {'resultado': resultados[i]},
      },
    });
  }

  return {'role': 'user', 'parts': partes};
}
