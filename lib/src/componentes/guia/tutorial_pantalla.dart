// Mini tutorial: una ventana con pasos (uno a la vez) que explica la pantalla.
// Aparece la primera vez que entras a cada pantalla, y con el botón "?".

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_guia.dart';
import '../../estado/estado_navegacion.dart';
import '../../guia/textos_guia.dart';
import '../../tema/colores.dart';

Future<void> mostrarTutorial(BuildContext context, Pagina pagina) async {
  final guia = guiasDePantallas[pagina]!;

  await showDialog(
    context: context,
    builder: (_) => _DialogoTutorial(guia: guia),
  );

  // Al cerrarlo (de cualquier forma) queda como visto.
  if (context.mounted) {
    await context.read<EstadoGuia>().marcarVista(pagina);
  }
}

class _DialogoTutorial extends StatefulWidget {
  final GuiaPantalla guia;

  const _DialogoTutorial({required this.guia});

  @override
  State<_DialogoTutorial> createState() => _DialogoTutorialState();
}

class _DialogoTutorialState extends State<_DialogoTutorial> {
  int _pasoActual = 0;

  bool get _esElUltimo => _pasoActual == widget.guia.pasos.length - 1;

  @override
  Widget build(BuildContext context) {
    final paso = widget.guia.pasos[_pasoActual];
    final total = widget.guia.pasos.length;

    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: ColoresUcal.primarioSuave,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(paso.icono, color: ColoresUcal.primarioOscuro, size: 28),
            ),
            const SizedBox(height: 16),
            Text(
              'Paso ${_pasoActual + 1} de $total',
              style: const TextStyle(fontSize: 12, color: ColoresUcal.textoSuave),
            ),
            const SizedBox(height: 4),
            Text(paso.titulo, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            Text(paso.texto, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 18),
            _Puntos(total: total, actual: _pasoActual),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Saltar'),
        ),
        if (_pasoActual > 0)
          OutlinedButton(
            onPressed: () => setState(() => _pasoActual--),
            child: const Text('Anterior'),
          ),
        FilledButton(
          onPressed: _siguiente,
          child: Text(_esElUltimo ? 'Entendido' : 'Siguiente'),
        ),
      ],
    );
  }

  void _siguiente() {
    if (_esElUltimo) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _pasoActual++);
  }
}

/// Los puntitos que indican en qué paso vas: ● ○ ○
class _Puntos extends StatelessWidget {
  final int total;
  final int actual;

  const _Puntos({required this.total, required this.actual});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 6),
            width: i == actual ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == actual ? ColoresUcal.primario : ColoresUcal.borde,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
