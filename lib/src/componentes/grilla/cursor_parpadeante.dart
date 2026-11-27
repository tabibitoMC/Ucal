// La barrita "|" que parpadea donde Gemini está escribiendo.

import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';

class CursorParpadeante extends StatefulWidget {
  const CursorParpadeante({super.key});

  @override
  State<CursorParpadeante> createState() => _CursorParpadeanteState();
}

class _CursorParpadeanteState extends State<CursorParpadeante>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animacion;

  @override
  void initState() {
    super.initState();
    // Va de visible a invisible y vuelve, cada medio segundo.
    _animacion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animacion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animacion,
      child: Container(
        width: 2,
        height: 16,
        margin: const EdgeInsets.only(left: 1),
        color: ColoresUcal.geminiAzul,
      ),
    );
  }
}
