// Las "manos" de Gemini en el modo autollenado.
//
// Gemini no puede tocar la tabla directamente. Lo que hace es pedir acciones
// ("crea la variable edad", "escribe 21 en la fila 3"). Este archivo:
//   1. Le describe a Gemini qué acciones existen (declaracionesDeHerramientas).
//   2. Convierte cada pedido en un objeto AccionIA.
//   3. Valida y aplica la acción sobre el Dataset (aplicarAccion).
//
// La interfaz se mete entre el paso 2 y el 3 para animar el cursor.

import '../modelos/dataset.dart';
import '../modelos/variable.dart';
import 'cliente_gemini.dart';

// -----------------------------------------------------------------------------
// 1. Descripción de las herramientas (formato de la API de Gemini)
// -----------------------------------------------------------------------------

const declaracionesDeHerramientas = [
  {
    'name': 'crear_variable',
    'description': 'Crea una columna nueva en la tabla de datos.',
    'parameters': {
      'type': 'object',
      'properties': {
        'nombre': {'type': 'string', 'description': 'Nombre corto sin espacios, ej: edad, nota_final'},
        'etiqueta': {'type': 'string', 'description': 'Descripción legible, ej: Edad en años'},
        'tipo': {'type': 'string', 'enum': ['numerica', 'texto']},
        'nivel': {'type': 'string', 'enum': ['nominal', 'ordinal', 'escala']},
      },
      'required': ['nombre', 'tipo', 'nivel'],
    },
  },
  {
    'name': 'etiquetar_valor',
    'description': 'Asigna un texto a un código. Ej: en sexo, el valor 1 significa Hombre.',
    'parameters': {
      'type': 'object',
      'properties': {
        'variable': {'type': 'string'},
        'valor': {'type': 'string'},
        'etiqueta': {'type': 'string'},
      },
      'required': ['variable', 'valor', 'etiqueta'],
    },
  },
  {
    'name': 'escribir_fila',
    'description': 'Escribe un caso completo. Los valores van en el MISMO orden '
        'en que se crearon las variables. Usa "" para un dato que falta.',
    'parameters': {
      'type': 'object',
      'properties': {
        'fila': {'type': 'integer', 'description': 'Número de caso, empezando en 1'},
        'valores': {
          'type': 'array',
          'items': {'type': 'string'},
        },
      },
      'required': ['fila', 'valores'],
    },
  },
  {
    'name': 'escribir_celda',
    'description': 'Escribe o corrige una sola celda.',
    'parameters': {
      'type': 'object',
      'properties': {
        'fila': {'type': 'integer', 'description': 'Número de caso, empezando en 1'},
        'variable': {'type': 'string'},
        'valor': {'type': 'string'},
      },
      'required': ['fila', 'variable', 'valor'],
    },
  },
  {
    'name': 'comentar',
    'description': 'Explica al usuario una decisión que tomaste (ej: por qué excluiste filas).',
    'parameters': {
      'type': 'object',
      'properties': {
        'texto': {'type': 'string'},
      },
      'required': ['texto'],
    },
  },
];

// -----------------------------------------------------------------------------
// 2. Acciones: cada pedido de Gemini convertido en un objeto con nombre claro
// -----------------------------------------------------------------------------

sealed class AccionIA {}

class AccionCrearVariable extends AccionIA {
  final Variable variable;
  AccionCrearVariable(this.variable);
}

class AccionEtiquetarValor extends AccionIA {
  final String variable;
  final String valor;
  final String etiqueta;
  AccionEtiquetarValor(this.variable, this.valor, this.etiqueta);
}

class AccionEscribirFila extends AccionIA {
  final int fila; // ya convertida a índice desde 0
  final List<String> valores;
  AccionEscribirFila(this.fila, this.valores);
}

class AccionEscribirCelda extends AccionIA {
  final int fila; // ya convertida a índice desde 0
  final String variable;
  final String valor;
  AccionEscribirCelda(this.fila, this.variable, this.valor);
}

class AccionComentario extends AccionIA {
  final String texto;
  AccionComentario(this.texto);
}

class AccionDesconocida extends AccionIA {
  final String nombre;
  AccionDesconocida(this.nombre);
}

AccionIA accionDesdeLlamada(LlamadaFuncion llamada) {
  final argumentos = llamada.argumentos;

  switch (llamada.nombre) {
    case 'crear_variable':
      return AccionCrearVariable(
        Variable(
          nombre: '${argumentos['nombre']}',
          etiqueta: '${argumentos['etiqueta'] ?? ''}',
          tipo: argumentos['tipo'] == 'texto' ? TipoVariable.texto : TipoVariable.numerica,
          nivel: _nivelDesdeTexto('${argumentos['nivel']}'),
        ),
      );

    case 'etiquetar_valor':
      return AccionEtiquetarValor(
        '${argumentos['variable']}',
        '${argumentos['valor']}',
        '${argumentos['etiqueta']}',
      );

    case 'escribir_fila':
      final valores = <String>[];
      for (final valor in (argumentos['valores'] as List? ?? [])) {
        valores.add('$valor');
      }
      return AccionEscribirFila(_numeroDeFila(argumentos['fila']), valores);

    case 'escribir_celda':
      return AccionEscribirCelda(
        _numeroDeFila(argumentos['fila']),
        '${argumentos['variable']}',
        '${argumentos['valor']}',
      );

    case 'comentar':
      return AccionComentario('${argumentos['texto']}');

    default:
      return AccionDesconocida(llamada.nombre);
  }
}

/// Gemini cuenta las filas desde 1 (como SPSS); nosotros desde 0.
int _numeroDeFila(dynamic valor) {
  final numero = int.tryParse('$valor') ?? 1;
  return numero - 1;
}

NivelMedida _nivelDesdeTexto(String texto) {
  switch (texto) {
    case 'nominal':
      return NivelMedida.nominal;
    case 'ordinal':
      return NivelMedida.ordinal;
    default:
      return NivelMedida.escala;
  }
}

// -----------------------------------------------------------------------------
// 3. Validar y aplicar una acción sobre los datos
// -----------------------------------------------------------------------------

/// Aplica la acción y devuelve 'ok' o un mensaje de error.
/// El mensaje vuelve a Gemini para que se corrija solo.
String aplicarAccion(Dataset datos, AccionIA accion) {
  switch (accion) {
    case AccionCrearVariable():
      if (datos.indiceDeVariable(accion.variable.nombre) != -1) {
        return 'error: ya existe una variable llamada "${accion.variable.nombre}"';
      }
      datos.agregarVariable(accion.variable);
      return 'ok';

    case AccionEtiquetarValor():
      final columna = datos.indiceDeVariable(accion.variable);
      if (columna == -1) {
        return 'error: no existe la variable "${accion.variable}"';
      }
      datos.variables[columna].etiquetasDeValor[accion.valor] = accion.etiqueta;
      return 'ok';

    case AccionEscribirFila():
      if (accion.fila < 0) {
        return 'error: las filas empiezan en 1';
      }
      if (accion.valores.length != datos.cantidadDeVariables) {
        return 'error: enviaste ${accion.valores.length} valores pero hay '
            '${datos.cantidadDeVariables} variables';
      }
      for (var columna = 0; columna < accion.valores.length; columna++) {
        datos.escribirCelda(accion.fila, columna, accion.valores[columna]);
      }
      return _revisarTipos(datos, accion.fila);

    case AccionEscribirCelda():
      final columna = datos.indiceDeVariable(accion.variable);
      if (columna == -1) {
        return 'error: no existe la variable "${accion.variable}"';
      }
      if (accion.fila < 0) {
        return 'error: las filas empiezan en 1';
      }
      datos.escribirCelda(accion.fila, columna, accion.valor);
      return _revisarTipos(datos, accion.fila);

    case AccionComentario():
      return 'ok';

    case AccionDesconocida():
      return 'error: la herramienta "${accion.nombre}" no existe';
  }
}

/// Avisa (sin bloquear) si se escribió texto en una variable numérica.
String _revisarTipos(Dataset datos, int fila) {
  final problemas = <String>[];

  for (var columna = 0; columna < datos.cantidadDeVariables; columna++) {
    final variable = datos.variables[columna];
    final celda = datos.leerCelda(fila, columna);

    final esNumerica = variable.tipo == TipoVariable.numerica;
    if (esNumerica && celda.isNotEmpty && convertirANumero(celda) == null) {
      problemas.add('"$celda" en ${variable.nombre} no es un número');
    }
  }

  if (problemas.isEmpty) {
    return 'ok';
  }
  return 'escrito, pero revisa: ${problemas.join('; ')}';
}
