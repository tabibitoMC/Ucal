// La tarjeta blanca base que usan todas las pantallas.

import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import '../../tema/tema_ucal.dart';

class Tarjeta extends StatelessWidget {
  final Widget child;
  final String? titulo;
  final Widget? accion; // botón opcional a la derecha del título
  final EdgeInsets relleno;

  const Tarjeta({
    super.key,
    required this.child,
    this.titulo,
    this.accion,
    this.relleno = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    // La sombra va por fuera; el fondo blanco es un Material para que los
    // efectos de toque (ListTile, botones) se vean bien dentro de la tarjeta.
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radioTarjeta),
        boxShadow: const [
          BoxShadow(color: Color(0x0A000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Material(
        color: ColoresUcal.tarjeta,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radioTarjeta),
          side: const BorderSide(color: ColoresUcal.borde),
        ),
        child: Padding(
          padding: relleno,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (titulo != null) _construirTitulo(context),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _construirTitulo(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(titulo!, style: Theme.of(context).textTheme.titleMedium),
          ),
          if (accion != null) accion!,
        ],
      ),
    );
  }
}
