// Mensaje amable cuando una pantalla todavía no tiene contenido.

import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';

class EstadoVacio extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String mensaje;
  final Widget? accion;

  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: ColoresUcal.primarioSuave,
                shape: BoxShape.circle,
              ),
              child: Icon(icono, size: 34, color: ColoresUcal.primario),
            ),
            const SizedBox(height: 16),
            Text(titulo, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(color: ColoresUcal.textoSuave),
            ),
            if (accion != null) ...[
              const SizedBox(height: 18),
              accion!,
            ],
          ],
        ),
      ),
    );
  }
}
