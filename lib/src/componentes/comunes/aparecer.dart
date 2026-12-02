// Animaciones de entrada que responden a una acción del usuario: cuando se
// calcula algo nuevo, la tarjeta sube un poco mientras aparece y la gráfica
// se "dibuja" de izquierda a derecha. Solo pasa con lo recién creado, no
// cada vez que se baja por la lista.

import 'package:material_ui/material_ui.dart';

import '../../tema/movimiento.dart';

/// Aparece subiendo 16 px con un fundido. Con [activo] = false se muestra
/// directo (para lo que ya existía).
class Aparecer extends StatelessWidget {
  final Widget child;
  final bool activo;

  const Aparecer({super.key, required this.child, this.activo = true});

  @override
  Widget build(BuildContext context) {
    if (!activo || MediaQuery.of(context).disableAnimations) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duraciones.entrada,
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, avance, hijo) => Opacity(
        opacity: avance,
        child: Transform.translate(offset: Offset(0, 16 * (1 - avance)), child: hijo),
      ),
    );
  }
}

/// Muestra la gráfica de izquierda a derecha, como si se dibujara.
class RevelarDeIzquierda extends StatelessWidget {
  final Widget child;
  final bool activo;

  const RevelarDeIzquierda({super.key, required this.child, this.activo = true});

  @override
  Widget build(BuildContext context) {
    if (!activo || MediaQuery.of(context).disableAnimations) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
      child: child,
      builder: (context, avance, hijo) => ClipRect(clipper: _CorteHorizontal(avance), child: hijo),
    );
  }
}

/// Deja ver solo la parte izquierda: [fraccion] del ancho total.
class _CorteHorizontal extends CustomClipper<Rect> {
  final double fraccion;

  _CorteHorizontal(this.fraccion);

  @override
  Rect getClip(Size tamano) => Rect.fromLTWH(0, 0, tamano.width * fraccion, tamano.height);

  @override
  bool shouldReclip(_CorteHorizontal anterior) => anterior.fraccion != fraccion;
}

/// Un número que cuenta desde 0 hasta su valor (ej: "0 → 100 casos").
/// Si el texto no empieza con un número, se muestra tal cual.
class NumeroQueCuenta extends StatelessWidget {
  final String texto;
  final TextStyle estilo;

  const NumeroQueCuenta({super.key, required this.texto, required this.estilo});

  @override
  Widget build(BuildContext context) {
    final coincidencia = RegExp(r'^(\d+)(.*)$').firstMatch(texto);
    if (coincidencia == null || MediaQuery.of(context).disableAnimations) {
      return Text(texto, style: estilo);
    }
    final numero = int.parse(coincidencia.group(1)!);
    final resto = coincidencia.group(2)!; // por ejemplo " %"

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: numero.toDouble()),
      duration: Duraciones.entrada,
      curve: Curves.easeOutCubic,
      builder: (context, valor, _) => Text('${valor.round()}$resto', style: estilo),
    );
  }
}
