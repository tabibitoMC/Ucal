// Convierte una gráfica en una imagen PNG sin mostrarla en pantalla.
// Se usa para el informe de Word: las tarjetas de Resultados que no se ven
// (más abajo en la lista) no están dibujadas, así que se dibujan aparte.
//
// Cómo: se arma un "árbol de dibujo" propio (RenderView + PipelineOwner),
// se le pone la gráfica, se calcula su tamaño y se pinta, y luego se pide la
// imagen. Es lo mismo que hace Flutter con cada cuadro, pero fuera de la ventana.

import 'dart:ui' as ui;

import 'package:backend/backend.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../componentes/graficas/grafica_resultado.dart';
import '../tema/tema_ucal.dart';

const _tamano = Size(900, 460);
const _escala = 2.0; // el doble de píxeles, para que se vea nítida al imprimir

/// Dibuja [datos] (con su título encima) y devuelve el PNG.
Future<ImagenPng> capturarGrafica(DatosGrafica datos) async {
  final contenido = Container(
    color: Colors.white,
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(datos.titulo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        Expanded(child: GraficaResultado(datos: datos, alto: double.infinity)),
      ],
    ),
  );

  final bytes = await _dibujarFueraDePantalla(contenido);
  return ImagenPng(bytes, _tamano.width.toInt(), _tamano.height.toInt());
}

Future<List<int>> _dibujarFueraDePantalla(Widget widget) async {
  final marco = RenderRepaintBoundary();
  final vista = ui.PlatformDispatcher.instance.views.first;

  final raizDeDibujo = RenderView(
    view: vista,
    child: RenderPositionedBox(child: marco),
    configuration: ViewConfiguration(
      logicalConstraints: BoxConstraints.tight(_tamano),
      physicalConstraints: BoxConstraints.tight(_tamano),
    ),
  );

  final dibujo = PipelineOwner()..rootNode = raizDeDibujo;
  raizDeDibujo.prepareInitialFrame();

  final construccion = BuildOwner(focusManager: FocusManager());
  final raizDeWidgets = RenderObjectToWidgetAdapter<RenderBox>(
    container: marco,
    child: MediaQuery(
      data: const MediaQueryData(size: _tamano, disableAnimations: true),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Theme(data: crearTemaUcal(), child: Material(child: widget)),
      ),
    ),
  ).attachToRenderTree(construccion);

  // Un "cuadro" completo: construir widgets, medir y pintar.
  construccion.buildScope(raizDeWidgets);
  construccion.finalizeTree();
  dibujo.flushLayout();
  dibujo.flushCompositingBits();
  dibujo.flushPaint();

  final imagen = await marco.toImage(pixelRatio: _escala);
  final datos = await imagen.toByteData(format: ui.ImageByteFormat.png);
  imagen.dispose();
  return datos!.buffer.asUint8List();
}
