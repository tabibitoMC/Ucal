// Acciones del menú "Archivo": nuevo, abrir, guardar y exportar.
// El formato del archivo está en backend/lib/proyecto/; aquí solo se elige
// dónde guardar y se avisa al usuario cómo salió.

import 'dart:convert';
import 'dart:typed_data';

import 'package:backend/backend.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';
import 'archivos.dart';
import 'confirmar.dart';

Future<void> guardarProyecto(BuildContext context) async {
  final proyecto = context.read<EstadoProyecto>();
  final mensajero = ScaffoldMessenger.of(context);

  if (proyecto.datos.estaVacio) {
    mensajero.showSnackBar(const SnackBar(content: Text('No hay nada que guardar: la tabla está vacía.')));
    return;
  }

  final texto = proyectoComoJson(proyecto.datos, proyecto.nombreArchivo);
  final nombreSugerido = '${proyecto.nombreArchivo}.ucal';

  final guardadoEn = await FilePicker.saveFile(
    dialogTitle: 'Guardar proyecto de Ucal',
    fileName: nombreSugerido,
    bytes: Uint8List.fromList(utf8.encode(texto)),
    mimeType: 'application/json',
  );

  if (guardadoEn == null) {
    return; // el usuario canceló
  }

  final nombreFinal = guardadoEn.pathSegments.isEmpty ? nombreSugerido : guardadoEn.pathSegments.last;
  proyecto.marcarComoGuardado(Uri.decodeComponent(nombreFinal));
  mensajero.showSnackBar(SnackBar(content: Text('Proyecto guardado: $nombreFinal')));
}

Future<void> abrirProyecto(BuildContext context) async {
  final proyecto = context.read<EstadoProyecto>();
  final navegacion = context.read<EstadoNavegacion>();
  final mensajero = ScaffoldMessenger.of(context);

  if (proyecto.hayCambiosSinGuardar) {
    final seguir = await confirmarReemplazarDatos(context, 'Vas a abrir otro proyecto.');
    if (!seguir) {
      return;
    }
  }

  // Android no conoce la extensión ".ucal", así que dejamos elegir cualquier
  // archivo y revisamos la extensión nosotros.
  final archivo = await elegirCualquierArchivo();
  if (archivo == null) {
    return;
  }

  if (archivo.extension != 'ucal') {
    mensajero.showSnackBar(SnackBar(
      content: Text(
        '"${archivo.nombre}" no es un proyecto de Ucal (.ucal). '
        'Para un Excel o CSV usa "Importar".',
      ),
    ));
    return;
  }

  try {
    final datos = proyectoDesdeJson(decodificarTexto(archivo.bytes));
    proyecto.abrirProyecto(datos, archivo.nombre);
    navegacion.irA(Pagina.datos);
    mensajero.showSnackBar(SnackBar(
      content: Text('Proyecto abierto: ${datos.cantidadDeFilas} casos, ${datos.cantidadDeVariables} variables.'),
    ));
  } on FormatException catch (error) {
    mensajero.showSnackBar(SnackBar(content: Text(error.message)));
  }
}

Future<void> nuevoProyecto(BuildContext context) async {
  final proyecto = context.read<EstadoProyecto>();

  if (proyecto.hayCambiosSinGuardar) {
    final seguir = await confirmarReemplazarDatos(context, 'Vas a empezar un proyecto nuevo y vacío.');
    if (!seguir) {
      return;
    }
  }
  proyecto.nuevoProyecto();
}

/// Exporta la tabla como CSV para abrirla en Excel.
Future<void> exportarDatosCsv(BuildContext context, {required bool usarEtiquetas}) async {
  final proyecto = context.read<EstadoProyecto>();
  final mensajero = ScaffoldMessenger.of(context);

  if (proyecto.datos.estaVacio) {
    mensajero.showSnackBar(const SnackBar(content: Text('La tabla está vacía.')));
    return;
  }

  final texto = datasetComoCsv(proyecto.datos, usarEtiquetas: usarEtiquetas);

  // La marca BOM al inicio hace que Excel muestre bien las tildes y la ñ.
  final bytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(texto)]);

  final guardadoEn = await FilePicker.saveFile(
    dialogTitle: 'Exportar datos a CSV',
    fileName: '${proyecto.nombreArchivo}.csv',
    bytes: bytes,
    mimeType: 'text/csv',
  );

  if (guardadoEn != null) {
    mensajero.showSnackBar(const SnackBar(content: Text('Datos exportados. Puedes abrirlos con Excel.')));
  }
}
