// Importar un archivo sin IA y contarle al usuario qué se hizo.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';
import '../tema/colores.dart';
import 'archivos.dart';
import 'confirmar.dart';

Future<void> importarArchivoConMensajes(BuildContext context) async {
  final proyecto = context.read<EstadoProyecto>();
  final navegacion = context.read<EstadoNavegacion>();

  final seguir = await confirmarReemplazarDatos(context, 'Vas a importar un archivo nuevo.');
  if (!seguir) {
    return;
  }

  final archivo = await elegirArchivo(extensionesDeDatos);
  if (archivo == null || !context.mounted) {
    return;
  }

  // Un Excel puede traer varios casos, uno por hoja: preguntamos cuál.
  String? hoja;
  if (archivo.extension == 'xlsx') {
    final hojas = _hojasDelExcel(archivo);
    if (hojas.length > 1) {
      hoja = await _elegirHoja(context, archivo.nombre, hojas);
      if (hoja == null || !context.mounted) {
        return;
      }
    }
  }

  ResultadoImportacion resultado;
  try {
    resultado = importarSinIA(archivo, hoja: hoja);
    if (resultado.datos.estaVacio) {
      throw const FormatException('El archivo no tiene datos.');
    }
  } catch (error) {
    if (context.mounted) {
      await _mostrarError(context, error);
    }
    return;
  }

  proyecto.reemplazarDatos(resultado.datos, archivo.nombre);
  navegacion.irA(Pagina.datos);

  if (context.mounted) {
    await _mostrarResumen(context, resultado);
  }
}

List<String> _hojasDelExcel(ArchivoElegido archivo) {
  try {
    return hojasConDatos(archivo.bytes);
  } catch (_) {
    return []; // si el archivo está dañado, el error se muestra al importar
  }
}

/// Ventana para elegir la hoja. Devuelve null si el usuario cancela.
Future<String?> _elegirHoja(BuildContext context, String nombreArchivo, List<String> hojas) {
  return showDialog<String>(
    context: context,
    builder: (contextoDialogo) => SimpleDialog(
      title: const Text('¿Qué hoja quieres importar?'),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
          child: Text(
            '"$nombreArchivo" tiene ${hojas.length} hojas con datos. Ucal trabaja con una tabla a la vez.',
            style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 13),
          ),
        ),
        for (final hoja in hojas)
          SimpleDialogOption(
            onPressed: () => Navigator.of(contextoDialogo).pop(hoja),
            child: Row(
              children: [
                const Icon(Icons.table_chart_outlined, size: 18, color: ColoresUcal.primario),
                const SizedBox(width: 12),
                Text(hoja, style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Ventana con lo que se importó y los avisos (si los hay).
Future<void> _mostrarResumen(BuildContext context, ResultadoImportacion resultado) {
  final datos = resultado.datos;

  return showDialog(
    context: context,
    builder: (contextoDialogo) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.check_circle, color: ColoresUcal.verde),
          SizedBox(width: 10),
          Text('Archivo importado'),
        ],
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${datos.cantidadDeFilas} casos (filas) y ${datos.cantidadDeVariables} variables (columnas).',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                'Variables: ${_listaDeNombres(datos)}',
                style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 13),
              ),
              if (resultado.avisos.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Lo que hizo Ucal con tu archivo:', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                for (final aviso in resultado.avisos)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('•  '),
                        Expanded(child: Text(aviso, style: const TextStyle(fontSize: 13, height: 1.4))),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              const Text(
                'Siguiente paso: revisa en "Vista de variables" que el tipo y nivel de cada '
                'columna sean correctos, y agrega las etiquetas de los códigos (ej: 1 = Hombre).',
                style: TextStyle(fontSize: 13, color: ColoresUcal.textoSuave, height: 1.4),
              ),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(contextoDialogo).pop(),
          child: const Text('Entendido'),
        ),
      ],
    ),
  );
}

String _listaDeNombres(Dataset datos) {
  final nombres = <String>[];
  for (final variable in datos.variables) {
    nombres.add(variable.nombre);
  }
  return nombres.join(', ');
}

Future<void> _mostrarError(BuildContext context, Object error) {
  return showDialog(
    context: context,
    builder: (contextoDialogo) => AlertDialog(
      title: const Text('No se pudo leer el archivo'),
      content: Text(
        'Detalle: $error\n\n'
        'Si el archivo está desordenado, es un PDF o una foto, prueba con '
        '"Autollenar con Gemini".',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(contextoDialogo).pop(),
          child: const Text('Entendido'),
        ),
      ],
    ),
  );
}
