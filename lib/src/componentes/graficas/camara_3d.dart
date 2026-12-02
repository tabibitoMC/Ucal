// La "cámara" de las gráficas 3D: convierte un punto (x, y, z) en un punto
// de la pantalla, según cuánto se giró la gráfica.
//
// Las gráficas 3D trabajan en un cubo de -0.5 a 0.5 en cada eje (y = altura).
// Proyectar es hacer dos giros y quedarse con la parte de adelante:
//   1. giro:        alrededor del eje vertical (arrastrar a los lados)
//   2. inclinación: alrededor del eje horizontal (arrastrar arriba/abajo)
// No hay perspectiva (las cosas lejanas no se achican), como en SPSS.

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../tema/tema_ucal.dart';

class Punto3D {
  final double x;
  final double y;
  final double z;

  const Punto3D(this.x, this.y, this.z);
}

class Camara3D {
  final double giro;
  final double inclinacion;
  final Size tamano;

  const Camara3D({required this.giro, required this.inclinacion, required this.tamano});

  /// El cubo ocupa algo más de la mitad del lado menor (cabe girado).
  double get _escala => min(tamano.width * 0.55, tamano.height * 0.6);
  Offset get _centro => Offset(tamano.width / 2, tamano.height * 0.46);

  /// El punto ya girado: (x, y en pantalla sin escalar, profundidad).
  Punto3D girar(Punto3D p) {
    // 1. Girar alrededor del eje vertical.
    final x1 = p.x * cos(giro) + p.z * sin(giro);
    final z1 = -p.x * sin(giro) + p.z * cos(giro);
    // 2. Inclinar alrededor del eje horizontal.
    final y2 = p.y * cos(inclinacion) - z1 * sin(inclinacion);
    final z2 = p.y * sin(inclinacion) + z1 * cos(inclinacion);
    return Punto3D(x1, y2, z2);
  }

  Offset proyectar(Punto3D p) {
    final girado = girar(p);
    // En la pantalla "y" crece hacia abajo, por eso se resta.
    return _centro + Offset(girado.x * _escala, -girado.y * _escala);
  }

  /// Qué tan cerca está el punto de quien mira (más alto = más cerca).
  /// Sirve para dibujar primero lo de atrás y luego lo de adelante.
  double profundidad(Punto3D p) => girar(p).z;
}

/// Envuelve una gráfica 3D para que se pueda girar arrastrando (con el dedo
/// o el ratón). Doble toque vuelve a la vista inicial.
class Girable3D extends StatefulWidget {
  /// Arma el dibujo con la cámara actual.
  final CustomPainter Function(double giro, double inclinacion) pintor;

  const Girable3D({super.key, required this.pintor});

  @override
  State<Girable3D> createState() => _Girable3DState();
}

class _Girable3DState extends State<Girable3D> {
  static const _giroInicial = -0.6;
  static const _inclinacionInicial = 0.45;

  var _giro = _giroInicial;
  var _inclinacion = _inclinacionInicial;

  void _arrastrar(DragUpdateDetails detalle) {
    setState(() {
      _giro += detalle.delta.dx * 0.01;
      // La inclinación se limita para no mirar desde abajo del piso.
      _inclinacion = (_inclinacion + detalle.delta.dy * 0.01).clamp(0.05, 1.45);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onPanUpdate: _arrastrar,
            onDoubleTap: () => setState(() {
              _giro = _giroInicial;
              _inclinacion = _inclinacionInicial;
            }),
            child: MouseRegion(
              cursor: SystemMouseCursors.grab,
              child: CustomPaint(painter: widget.pintor(_giro, _inclinacion)),
            ),
          ),
        ),
        const Positioned(
          right: 4,
          top: 0,
          child: Text(
            'Arrastra para girar. Doble toque: vista inicial.',
            style: TextStyle(fontSize: 11, color: Color(0xFF8A939E)),
          ),
        ),
      ],
    );
  }
}

/// Escribe [texto] centrado en [posicion].
void escribirTexto(Canvas lienzo, String texto, Offset posicion, {double tamano = 11, Color? color, bool negrita = false}) {
  final pintor = TextPainter(
    text: TextSpan(
      text: texto,
      style: TextStyle(
        fontFamily: fuenteUcal, // el lienzo no hereda la letra del tema
        fontSize: tamano,
        color: color ?? const Color(0xFF5B6573),
        fontWeight: negrita ? FontWeight.w600 : FontWeight.w400,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: 120);
  pintor.paint(lienzo, posicion - Offset(pintor.width / 2, pintor.height / 2));
}
