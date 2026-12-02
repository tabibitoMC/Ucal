// Botón "Exportar a Word" de Resultados: dibuja las gráficas como imágenes,
// arma el .docx (el backend sabe cómo) y pregunta dónde guardarlo.

import 'dart:typed_data';

import 'package:backend/backend.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../estado/estado_proyecto.dart';
import 'capturar_grafica.dart';

const _meses = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];

Future<void> exportarInformeWord(BuildContext context) async {
  final proyecto = context.read<EstadoProyecto>();
  final mensajero = ScaffoldMessenger.of(context);

  if (proyecto.resultados.isEmpty) {
    mensajero.showSnackBar(const SnackBar(content: Text('Todavía no hay resultados para exportar.')));
    return;
  }

  // En el informe van en el orden en que se hicieron (el visor muestra el más nuevo arriba).
  final resultados = proyecto.resultados.reversed.toList();

  // Paso 1: una imagen por gráfica. Si alguna falla, el informe sale sin ella.
  final imagenes = <ImagenPng?>[];
  for (final resultado in resultados) {
    final grafica = resultado.grafica;
    if (grafica == null || grafica.tipo == TipoGrafica.ninguna) {
      imagenes.add(null);
      continue;
    }
    try {
      imagenes.add(await capturarGrafica(grafica));
    } catch (_) {
      imagenes.add(null);
    }
  }

  // Paso 2: el documento.
  final hoy = DateTime.now();
  final bytes = crearInformeWord(
    titulo: 'Informe de resultados',
    subtitulo: '${proyecto.nombreArchivo}. Generado con Ucal el ${hoy.day} de ${_meses[hoy.month - 1]} de ${hoy.year}.',
    resultados: resultados,
    imagenes: imagenes,
  );

  // Paso 3: guardar.
  final guardadoEn = await FilePicker.saveFile(
    dialogTitle: 'Exportar informe a Word',
    fileName: '${proyecto.nombreArchivo} - informe.docx',
    bytes: Uint8List.fromList(bytes),
    mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  );

  if (guardadoEn != null) {
    mensajero.showSnackBar(SnackBar(
      content: Text('Informe guardado con ${resultados.length} resultado(s). Ábrelo con Word o Google Docs.'),
    ));
  }
}
