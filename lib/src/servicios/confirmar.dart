// Preguntas de confirmación antes de acciones que borran el trabajo actual.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/estado_proyecto.dart';
import '../tema/colores.dart';

/// Si ya hay datos en la tabla, pregunta antes de reemplazarlos.
/// Devuelve true si se puede seguir.
Future<bool> confirmarReemplazarDatos(BuildContext context, String queVaAPasar) async {
  final proyecto = context.read<EstadoProyecto>();
  if (proyecto.datos.estaVacio) {
    return true; // no hay nada que perder
  }

  final respuesta = await showDialog<bool>(
    context: context,
    builder: (contextoDialogo) => AlertDialog(
      title: const Text('¿Reemplazar la tabla actual?'),
      content: Text(
        '$queVaAPasar\n\nTu tabla actual tiene ${proyecto.datos.cantidadDeFilas} filas y '
        '${proyecto.datos.cantidadDeVariables} variables. Si no la guardaste, se perderá.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(contextoDialogo).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: ColoresUcal.coral),
          onPressed: () => Navigator.of(contextoDialogo).pop(true),
          child: const Text('Reemplazar'),
        ),
      ],
    ),
  );
  return respuesta == true;
}
