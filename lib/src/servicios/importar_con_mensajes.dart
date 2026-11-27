// Importar un archivo sin IA y avisar al usuario cómo salió.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';
import 'archivos.dart';

Future<void> importarArchivoConMensajes(BuildContext context) async {
  final proyecto = context.read<EstadoProyecto>();
  final navegacion = context.read<EstadoNavegacion>();
  final mensajero = ScaffoldMessenger.of(context);

  final archivo = await elegirArchivo(extensionesDeDatos);
  if (archivo == null) {
    return;
  }

  try {
    final datos = importarSinIA(archivo);
    proyecto.reemplazarDatos(datos, archivo.nombre);
    navegacion.irA(Pagina.datos);

    mensajero.showSnackBar(SnackBar(
      content: Text(
        'Se importaron ${datos.cantidadDeFilas} casos y ${datos.cantidadDeVariables} variables. '
        'Revisa los tipos en "Vista de variables".',
      ),
    ));
  } catch (error) {
    mensajero.showSnackBar(SnackBar(
      content: Text('No se pudo leer el archivo. Prueba con "Autollenar con Gemini". ($error)'),
    ));
  }
}
