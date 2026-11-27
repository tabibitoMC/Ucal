// Modo Consejos: Gemini lee la tabla y lo que el usuario piensa hacer,
// y devuelve consejos que pueden apuntar a celdas concretas.
//
// Aquí no usamos herramientas sino "respuesta estructurada": le pedimos a
// Gemini que conteste con un JSON de forma fija, así no hay que adivinar
// cómo interpretar su texto.

import 'dart:convert';

import '../modelos/dataset.dart';
import 'cliente_gemini.dart';
import 'prompts/prompt_consejos.dart';
import 'texto_dataset.dart';

enum TipoConsejo { error, aviso, idea }

class Consejo {
  final TipoConsejo tipo;
  final String mensaje;

  /// Celda a resaltar (opcional). fila empieza en 0.
  final int? fila;
  final String? variable;

  Consejo({required this.tipo, required this.mensaje, this.fila, this.variable});

  bool get apuntaACelda => fila != null && variable != null;
}

class RespuestaConsejos {
  final String resumen;
  final List<Consejo> consejos;

  RespuestaConsejos(this.resumen, this.consejos);
}

/// La forma del JSON que pedimos a Gemini.
const _esquemaConsejos = {
  'type': 'OBJECT',
  'properties': {
    'resumen': {'type': 'STRING'},
    'consejos': {
      'type': 'ARRAY',
      'items': {
        'type': 'OBJECT',
        'properties': {
          'tipo': {'type': 'STRING', 'enum': ['error', 'aviso', 'idea']},
          'mensaje': {'type': 'STRING'},
          'fila': {'type': 'INTEGER', 'description': 'Fila desde 1, si aplica'},
          'variable': {'type': 'STRING', 'description': 'Nombre de la variable, si aplica'},
        },
        'required': ['tipo', 'mensaje'],
      },
    },
  },
  'required': ['resumen', 'consejos'],
};

Future<RespuestaConsejos> pedirConsejos({
  required ClienteGemini cliente,
  required Dataset datos,
  String queQuiereHacer = '',
}) async {
  var pedido = 'Revisa esta tabla de datos y dame consejos.\n\n${datasetComoTexto(datos)}';
  if (queQuiereHacer.trim().isNotEmpty) {
    pedido += '\n\nLo que el usuario piensa hacer: $queQuiereHacer';
  }

  final respuesta = await cliente.generar(
    historial: [mensajeDeUsuario(pedido)],
    instrucciones: promptConsejos,
    esquemaRespuesta: _esquemaConsejos,
  );

  return _leerConsejos(respuesta.texto);
}

RespuestaConsejos _leerConsejos(String textoJson) {
  final json = jsonDecode(textoJson) as Map<String, dynamic>;
  final consejos = <Consejo>[];

  for (final item in (json['consejos'] as List? ?? [])) {
    final filaDesdeUno = item['fila'] as int?;

    consejos.add(Consejo(
      tipo: _tipoDesdeTexto('${item['tipo']}'),
      mensaje: '${item['mensaje']}',
      fila: filaDesdeUno == null ? null : filaDesdeUno - 1,
      variable: item['variable'] as String?,
    ));
  }

  return RespuestaConsejos('${json['resumen'] ?? ''}', consejos);
}

TipoConsejo _tipoDesdeTexto(String texto) {
  switch (texto) {
    case 'error':
      return TipoConsejo.error;
    case 'aviso':
      return TipoConsejo.aviso;
    default:
      return TipoConsejo.idea;
  }
}
