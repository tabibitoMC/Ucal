// Diálogo para editar las etiquetas de valor de una variable.
// Ejemplo: en "sexo", 1 = Hombre y 2 = Mujer.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_proyecto.dart';
import '../../tema/colores.dart';

Future<void> mostrarDialogoEtiquetasValor(BuildContext context, Variable variable) {
  return showDialog(
    context: context,
    builder: (_) => _DialogoEtiquetasValor(variable: variable),
  );
}

class _DialogoEtiquetasValor extends StatefulWidget {
  final Variable variable;
  const _DialogoEtiquetasValor({required this.variable});

  @override
  State<_DialogoEtiquetasValor> createState() => _DialogoEtiquetasValorState();
}

class _DialogoEtiquetasValorState extends State<_DialogoEtiquetasValor> {
  final _valor = TextEditingController();
  final _etiqueta = TextEditingController();

  @override
  void dispose() {
    _valor.dispose();
    _etiqueta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final etiquetas = widget.variable.etiquetasDeValor;

    return AlertDialog(
      title: Text('Valores de "${widget.variable.nombre}"'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Formulario para agregar una etiqueta nueva.
            Row(
              children: [
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _valor,
                    decoration: const InputDecoration(hintText: 'Valor'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _etiqueta,
                    decoration: const InputDecoration(hintText: 'Etiqueta'),
                    onSubmitted: (_) => _agregar(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: ColoresUcal.primario),
                  onPressed: _agregar,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (etiquetas.isEmpty)
              const Text('Sin etiquetas todavía.', style: TextStyle(color: ColoresUcal.textoSuave)),
            for (final entrada in etiquetas.entries)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor: ColoresUcal.primarioSuave,
                  child: Text(entrada.key, style: const TextStyle(fontSize: 12)),
                ),
                title: Text(entrada.value),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => _quitar(entrada.key),
                ),
              ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Listo'),
        ),
      ],
    );
  }

  void _agregar() {
    final valor = _valor.text.trim();
    final etiqueta = _etiqueta.text.trim();
    if (valor.isEmpty || etiqueta.isEmpty) {
      return;
    }

    setState(() => widget.variable.etiquetasDeValor[valor] = etiqueta);
    context.read<EstadoProyecto>().avisarCambioDeVariable();
    _valor.clear();
    _etiqueta.clear();
  }

  void _quitar(String valor) {
    setState(() => widget.variable.etiquetasDeValor.remove(valor));
    context.read<EstadoProyecto>().avisarCambioDeVariable();
  }
}
