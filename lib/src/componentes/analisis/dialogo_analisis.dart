// Diálogo para elegir las variables de un análisis y ejecutarlo.
// Es genérico: lee las entradas que pide el análisis desde el catálogo.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_navegacion.dart';
import '../../estado/estado_proyecto.dart';
import '../../tema/colores.dart';

Future<void> mostrarDialogoAnalisis(BuildContext context, DefinicionAnalisis analisis) {
  return showDialog(
    context: context,
    builder: (_) => DialogoAnalisis(analisis: analisis),
  );
}

class DialogoAnalisis extends StatefulWidget {
  final DefinicionAnalisis analisis;

  const DialogoAnalisis({super.key, required this.analisis});

  @override
  State<DialogoAnalisis> createState() => _DialogoAnalisisState();
}

class _DialogoAnalisisState extends State<DialogoAnalisis> {
  // Una columna elegida por cada entrada que pide el análisis.
  late final List<int?> _columnasElegidas;

  @override
  void initState() {
    super.initState();
    _columnasElegidas = List.filled(widget.analisis.entradas.length, null);
  }

  bool get _todoElegido => !_columnasElegidas.contains(null);

  @override
  Widget build(BuildContext context) {
    final datos = context.watch<EstadoProyecto>().datos;

    return AlertDialog(
      title: Text(widget.analisis.nombre),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.analisis.descripcion,
              style: const TextStyle(color: ColoresUcal.textoSuave),
            ),
            const SizedBox(height: 18),
            for (var i = 0; i < widget.analisis.entradas.length; i++)
              _selectorDeVariable(datos, i),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Ejecutar'),
          onPressed: _todoElegido ? _ejecutar : null,
        ),
      ],
    );
  }

  Widget _selectorDeVariable(Dataset datos, int indiceEntrada) {
    final entrada = widget.analisis.entradas[indiceEntrada];

    // Solo ofrecemos las variables que sirven para esta entrada.
    final opciones = <DropdownMenuItem<int>>[];
    for (var columna = 0; columna < datos.cantidadDeVariables; columna++) {
      final variable = datos.variables[columna];
      if (variableEsCompatible(entrada, variable)) {
        opciones.add(DropdownMenuItem(value: columna, child: Text(variable.nombreVisible)));
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<int>(
        initialValue: _columnasElegidas[indiceEntrada],
        items: opciones,
        decoration: InputDecoration(
          labelText: entrada.nombre,
          helperText: entrada.ayuda,
        ),
        onChanged: (columna) {
          setState(() => _columnasElegidas[indiceEntrada] = columna);
        },
      ),
    );
  }

  void _ejecutar() {
    final columnas = <int>[];
    for (final columna in _columnasElegidas) {
      columnas.add(columna!);
    }

    context.read<EstadoProyecto>().ejecutar(widget.analisis.id, columnas);
    context.read<EstadoNavegacion>().irA(Pagina.resultados);
    Navigator.of(context).pop();
  }
}
