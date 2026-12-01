// Fondo de papel milimetrado: líneas finas cada 10 px y un poco más
// marcadas cada 50 px, como la hoja donde se dibujan las gráficas a mano.

import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';

class FondoCuadriculado extends StatelessWidget {
  final Widget child;

  const FondoCuadriculado({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _PintorCuadricula(),
      child: child,
    );
  }
}

class _PintorCuadricula extends CustomPainter {
  const _PintorCuadricula();

  static const _paso = 10.0;
  static const _cadaCuantasMarcada = 5;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = ColoresUcal.fondo);

    final fina = Paint()
      ..color = ColoresUcal.cuadricula.withValues(alpha: 0.45)
      ..strokeWidth = 0.5;
    final marcada = Paint()
      ..color = ColoresUcal.cuadricula
      ..strokeWidth = 1;

    // Líneas verticales.
    var i = 0;
    for (var x = 0.0; x <= size.width; x += _paso) {
      final pincel = i % _cadaCuantasMarcada == 0 ? marcada : fina;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), pincel);
      i++;
    }

    // Líneas horizontales.
    i = 0;
    for (var y = 0.0; y <= size.height; y += _paso) {
      final pincel = i % _cadaCuantasMarcada == 0 ? marcada : fina;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pincel);
      i++;
    }
  }

  // La cuadrícula nunca cambia: no hace falta repintarla.
  @override
  bool shouldRepaint(_PintorCuadricula oldDelegate) => false;
}
