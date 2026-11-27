// Modo Revisión (debug): el análisis ya está hecho y Gemini lo audita.
// No recalcula nada: lee los resultados que Ucal calculó y opina.

import 'dart:convert';

import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'cliente_gemini.dart';
import 'prompts/prompt_revision.dart';
import 'texto_dataset.dart';

enum Veredicto { correcto, mejorable, faltaAlgo }

class Revision {
  final Veredicto veredicto;
  final String resumen;
  final List<String> observaciones;

  Revision(this.veredicto, this.resumen, this.observaciones);
}

const _esquemaRevision = {
  'type': 'OBJECT',
  'properties': {
    'veredicto': {'type': 'STRING', 'enum': ['correcto', 'mejorable', 'falta_algo']},
    'resumen': {'type': 'STRING'},
    'observaciones': {
      'type': 'ARRAY',
      'items': {'type': 'STRING'},
    },
  },
  'required': ['veredicto', 'resumen', 'observaciones'],
};

Future<Revision> revisarResultado({
  required ClienteGemini cliente,
  required Dataset datos,
  required Resultado resultado,
}) async {
  final pedido = 'Revisa este análisis.\n\n'
      'RESULTADO:\n${resultado.comoTexto()}\n\n'
      'DATOS USADOS:\n${datasetComoTexto(datos)}';

  final respuesta = await cliente.generar(
    historial: [mensajeDeUsuario(pedido)],
    instrucciones: promptRevision,
    esquemaRespuesta: _esquemaRevision,
  );

  final json = jsonDecode(respuesta.texto) as Map<String, dynamic>;

  final observaciones = <String>[];
  for (final observacion in (json['observaciones'] as List? ?? [])) {
    observaciones.add('$observacion');
  }

  return Revision(
    _veredictoDesdeTexto('${json['veredicto']}'),
    '${json['resumen'] ?? ''}',
    observaciones,
  );
}

Veredicto _veredictoDesdeTexto(String texto) {
  switch (texto) {
    case 'correcto':
      return Veredicto.correcto;
    case 'mejorable':
      return Veredicto.mejorable;
    default:
      return Veredicto.faltaAlgo;
  }
}
