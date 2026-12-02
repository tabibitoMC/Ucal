// "Gemi": el avatar animado del asistente, una carita redonda al estilo de
// los personajes de consola (cabeza grande, ojos ovalados, mejillas).
//
// Cómo está hecho:
//   - Un reloj (AnimationController) que da vueltas cada 6 segundos. Con ese
//     tiempo se calcula todo: el balanceo de la cabeza, cuándo parpadea y
//     hacia dónde mira. Así hay UNA sola animación, no diez.
//   - El dibujo es un CustomPainter con círculos, óvalos y curvas.
//
// Estados:
//   - tranquilo: respira, parpadea y mira a los lados de vez en cuando.
//   - pensando:  mira hacia arriba, levanta una ceja y aparecen "…".
//   - contento:  al terminar de pensar, cierra los ojos (^ ^) y salta.

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import '../../tema/movimiento.dart';

class AvatarGemini extends StatefulWidget {
  final double tamano;

  /// true mientras Gemini está trabajando.
  final bool pensando;

  /// Mostrar la burbuja de "…" al pensar (solo en los tamaños grandes).
  final bool conBurbuja;

  /// false = carita quieta (junto a cada mensaje del chat, para no tener
  /// decenas de animaciones a la vez).
  final bool animado;

  const AvatarGemini({
    super.key,
    required this.tamano,
    this.pensando = false,
    this.conBurbuja = false,
    this.animado = true,
  });

  @override
  State<AvatarGemini> createState() => _AvatarGeminiState();
}

class _AvatarGeminiState extends State<AvatarGemini> with TickerProviderStateMixin {
  // El reloj: va de 0 a 1 cada 6 segundos, una y otra vez.
  late final _reloj = AnimationController(vsync: this, duration: const Duration(seconds: 6));

  // La alegría: dura 1.6 s después de que Gemini termina de pensar.
  late final _alegria = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

  @override
  void initState() {
    super.initState();
    if (movimientoContinuoPermitido && widget.animado) {
      _reloj.repeat();
    }
  }

  @override
  void didUpdateWidget(AvatarGemini anterior) {
    super.didUpdateWidget(anterior);
    // Terminó de pensar: se pone contento un momento.
    if (anterior.pensando && !widget.pensando && movimientoContinuoPermitido) {
      _alegria.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _reloj.dispose();
    _alegria.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quieto = MediaQuery.of(context).disableAnimations || !widget.animado;

    return SizedBox.square(
      dimension: widget.tamano,
      child: AnimatedBuilder(
        animation: Listenable.merge([_reloj, _alegria]),
        builder: (context, _) {
          // Sin repetir, el reloj se queda en 0 y la pose es la de reposo.
          // Quieto: una pose fija, pero igual se nota si está pensando.
          final pose = quieto
              ? _Pose.calcular(segundos: 0.4, pensando: widget.pensando, alegria: 0)
              : _Pose.calcular(
                  segundos: _reloj.value * 6,
                  pensando: widget.pensando,
                  alegria: _alegria.isAnimating ? _alegria.value : 0,
                );
          return CustomPaint(
            painter: _PintorAvatar(pose, conBurbuja: widget.conBurbuja && widget.pensando),
          );
        },
      ),
    );
  }
}

/// Cómo está la cara en un instante. Todo en fracciones del tamaño.
class _Pose {
  final double subida; // cuánto sube la cabeza (balanceo o salto)
  final double giro; // inclinación de la cabeza, en radianes
  final double parpado; // 0 = ojos abiertos, 1 = cerrados
  final Offset mirada; // hacia dónde miran las pupilas (-1..1)
  final bool ojosFelices; // ojos en forma de ^ ^
  final double sonrisa; // 0 = sonrisa normal, 1 = boca abierta de alegría
  final bool cejaLevantada;
  final double puntos; // para animar los "…" (0..1)

  const _Pose({
    this.subida = 0,
    this.giro = 0,
    this.parpado = 0,
    this.mirada = Offset.zero,
    this.ojosFelices = false,
    this.sonrisa = 0,
    this.cejaLevantada = false,
    this.puntos = 0,
  });

  factory _Pose.calcular({required double segundos, required bool pensando, required double alegria}) {
    // Respirar: sube y baja suave cada 3 segundos.
    final respiracion = sin(segundos * 2 * pi / 3) * 0.015;

    if (alegria > 0) {
      // Salto: una parábola que sube y vuelve en la primera mitad.
      final salto = alegria < 0.5 ? sin(alegria * 2 * pi) * 0.07 : 0.0;
      return _Pose(subida: salto + respiracion, ojosFelices: true, sonrisa: 1 - alegria * 0.6);
    }

    if (pensando) {
      return _Pose(
        subida: respiracion,
        giro: sin(segundos * pi) * 0.06, // la cabeza se mece de lado a lado
        mirada: const Offset(0.6, -0.8), // mira arriba a la derecha
        cejaLevantada: true,
        puntos: (segundos % 1.2) / 1.2,
      );
    }

    return _Pose(
      subida: respiracion,
      parpado: _parpadeo(segundos),
      mirada: _miradaTranquila(segundos),
    );
  }

  /// Parpadea dos veces por vuelta: a los 2.0 s y a los 4.6 s (dura 0.16 s).
  static double _parpadeo(double segundos) {
    for (final inicio in const [2.0, 4.6]) {
      final t = (segundos - inicio) / 0.16;
      if (t >= 0 && t <= 1) {
        return 1 - (2 * t - 1).abs(); // sube a 1 y vuelve a 0
      }
    }
    return 0;
  }

  /// Mira a la izquierda entre 3.0 y 4.0 s y a la derecha entre 5.0 y 5.8 s.
  static Offset _miradaTranquila(double segundos) {
    if (segundos > 3.0 && segundos < 4.0) {
      return Offset(-sin((segundos - 3.0) * pi), 0);
    }
    if (segundos > 5.0 && segundos < 5.8) {
      return Offset(sin((segundos - 5.0) / 0.8 * pi) * 0.8, 0.2);
    }
    return Offset.zero;
  }
}

class _PintorAvatar extends CustomPainter {
  final _Pose pose;
  final bool conBurbuja;

  _PintorAvatar(this.pose, {required this.conBurbuja});

  static const _piel = Color(0xFFFFE3CC);
  static const _tinta = ColoresUcal.lateral;

  @override
  void paint(Canvas lienzo, Size tamano) {
    final s = tamano.width;
    lienzo.save();
    // Mover y girar toda la cabeza desde su centro.
    lienzo.translate(s / 2, s / 2 - pose.subida * s);
    lienzo.rotate(pose.giro);

    _cabeza(lienzo, s);
    _pelo(lienzo, s);
    _ojos(lienzo, s);
    _cejas(lienzo, s);
    _mejillas(lienzo, s);
    _boca(lienzo, s);
    lienzo.restore();

    if (conBurbuja) {
      _burbujaPensando(lienzo, s);
    }
  }

  void _cabeza(Canvas lienzo, double s) {
    final cara = Rect.fromCenter(center: Offset(0, s * 0.04), width: s * 0.8, height: s * 0.78);
    lienzo.drawOval(cara, Paint()..color = _piel);
    lienzo.drawOval(
      cara,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.018
        ..color = const Color(0xFFE9C4A8),
    );
  }

  /// Pelo con los colores de Gemini: sigue la forma de la cabeza por arriba
  /// y cae en un flequillo de lado. Lleva una chispa (la "estrellita").
  void _pelo(Canvas lienzo, double s) {
    // Un poco más grande que la cara, para que tape su borde.
    final cabeza = Rect.fromCenter(center: Offset(0, s * 0.04), width: s * 0.84, height: s * 0.82);
    final pelo = Path()
      ..moveTo(-s * 0.42, s * 0.06)
      ..arcTo(cabeza, pi, pi, false) // de izquierda a derecha por arriba
      ..lineTo(s * 0.41, s * 0.1) // patilla derecha
      ..cubicTo(s * 0.36, -s * 0.06, s * 0.2, -s * 0.13, s * 0.02, -s * 0.1) // flequillo
      ..cubicTo(-s * 0.14, -s * 0.07, -s * 0.3, -s * 0.06, -s * 0.36, s * 0.12) // hasta la patilla izquierda
      ..close();
    final rect = Rect.fromLTWH(-s * 0.44, -s * 0.38, s * 0.88, s * 0.5);
    lienzo.drawPath(pelo, Paint()..shader = ColoresUcal.degradadoGemini.createShader(rect));

    // Chispa de 4 puntas sobre el pelo.
    final centro = Offset(s * 0.2, -s * 0.22);
    final r = s * 0.06;
    final chispa = Path()
      ..moveTo(centro.dx, centro.dy - r)
      ..quadraticBezierTo(centro.dx, centro.dy, centro.dx + r, centro.dy)
      ..quadraticBezierTo(centro.dx, centro.dy, centro.dx, centro.dy + r)
      ..quadraticBezierTo(centro.dx, centro.dy, centro.dx - r, centro.dy)
      ..quadraticBezierTo(centro.dx, centro.dy, centro.dx, centro.dy - r)
      ..close();
    lienzo.drawPath(chispa, Paint()..color = Colors.white.withValues(alpha: 0.9));
  }

  void _ojos(Canvas lienzo, double s) {
    for (final lado in const [-1.0, 1.0]) {
      final centro = Offset(lado * s * 0.15, s * 0.08);

      if (pose.ojosFelices) {
        // Ojos ^ ^ (contento).
        final arco = Path()
          ..moveTo(centro.dx - s * 0.055, centro.dy + s * 0.02)
          ..quadraticBezierTo(centro.dx, centro.dy - s * 0.06, centro.dx + s * 0.055, centro.dy + s * 0.02);
        lienzo.drawPath(
          arco,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.03
            ..strokeCap = StrokeCap.round
            ..color = _tinta,
        );
        continue;
      }

      // Óvalo que se aplasta al parpadear.
      final alto = s * 0.15 * (1 - pose.parpado * 0.92);
      final pupila = centro + Offset(pose.mirada.dx * s * 0.025, pose.mirada.dy * s * 0.025);
      lienzo.drawOval(Rect.fromCenter(center: pupila, width: s * 0.085, height: alto), Paint()..color = _tinta);
      if (pose.parpado < 0.5) {
        // Brillo blanco del ojo.
        lienzo.drawCircle(pupila + Offset(-s * 0.012, -alto * 0.22), s * 0.015, Paint()..color = Colors.white);
      }
    }
  }

  void _cejas(Canvas lienzo, double s) {
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.022
      ..strokeCap = StrokeCap.round
      ..color = _tinta.withValues(alpha: 0.75);
    for (final lado in const [-1.0, 1.0]) {
      final levantada = pose.cejaLevantada && lado > 0 ? s * 0.035 : 0.0;
      final y = -s * 0.035 - levantada;
      final ceja = Path()
        ..moveTo(lado * s * 0.10, y + s * 0.006)
        ..quadraticBezierTo(lado * s * 0.15, y - s * 0.018, lado * s * 0.20, y + s * 0.006);
      lienzo.drawPath(ceja, pincel);
    }
  }

  void _mejillas(Canvas lienzo, double s) {
    final rubor = Paint()..color = const Color(0xFFFF8A8A).withValues(alpha: 0.35);
    for (final lado in const [-1.0, 1.0]) {
      lienzo.drawOval(
        Rect.fromCenter(center: Offset(lado * s * 0.25, s * 0.2), width: s * 0.1, height: s * 0.06),
        rubor,
      );
    }
  }

  /// Sonrisa: una curva; con alegría se abre y se ve la lengua.
  void _boca(Canvas lienzo, double s) {
    final ancho = s * (0.12 + 0.06 * pose.sonrisa);
    final y = s * 0.25;

    if (pose.sonrisa > 0.1) {
      final boca = Path()
        ..moveTo(-ancho / 2, y)
        ..quadraticBezierTo(0, y + s * 0.14 * pose.sonrisa, ancho / 2, y)
        ..close();
      lienzo.drawPath(boca, Paint()..color = _tinta);
      lienzo.save();
      lienzo.clipPath(boca);
      lienzo.drawCircle(Offset(0, y + s * 0.08 * pose.sonrisa), s * 0.04, Paint()..color = const Color(0xFFFF7A85));
      lienzo.restore();
      return;
    }

    final sonrisa = Path()
      ..moveTo(-ancho / 2, y)
      ..quadraticBezierTo(0, y + s * 0.06, ancho / 2, y);
    lienzo.drawPath(
      sonrisa,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.026
        ..strokeCap = StrokeCap.round
        ..color = _tinta,
    );
  }

  /// Nubecita con tres puntos que suben uno tras otro.
  void _burbujaPensando(Canvas lienzo, double s) {
    final centro = Offset(s * 0.86, s * 0.12);
    lienzo.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: centro, width: s * 0.34, height: s * 0.18), Radius.circular(s * 0.09)),
      Paint()..color = Colors.white,
    );
    for (var i = 0; i < 3; i++) {
      final fase = (pose.puntos - i * 0.18) % 1;
      final salto = fase < 0.4 ? sin(fase / 0.4 * pi) * s * 0.03 : 0.0;
      lienzo.drawCircle(
        centro + Offset((i - 1) * s * 0.085, -salto),
        s * 0.025,
        Paint()..color = ColoresUcal.geminiVioleta,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorAvatar anterior) => true;
}
