// Diálogo para elegir las variables de un análisis o de una gráfica y ejecutarlo.
// Es genérico: lee las entradas que pide cada uno desde su catálogo.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_navegacion.dart';
import '../../estado/estado_proyecto.dart';
import '../../tema/colores.dart';
import '../guia/pregunta_de_ejemplo.dart';

/// [esGrafica] decide si se ejecuta como análisis o como gráfica.
Future<void> mostrarDialogoAnalisis(
  BuildContext context,
  DefinicionAnalisis analisis, {
  bool esGrafica = false,
}) {
  return showDialog(
    context: context,
    builder: (_) => DialogoAnalisis(analisis: analisis, esGrafica: esGrafica),
  );
}

class DialogoAnalisis extends StatefulWidget {
  final DefinicionAnalisis analisis;
  final bool esGrafica;

  const DialogoAnalisis({super.key, required this.analisis, this.esGrafica = false});

  @override
  State<DialogoAnalisis> createState() => _DialogoAnalisisState();
}

class _DialogoAnalisisState extends State<DialogoAnalisis> {
  // Una columna elegida por cada entrada. null = falta elegir; -1 = "ninguna".
  late final List<int?> _columnasElegidas;

  @override
  void initState() {
    super.initState();
    _columnasElegidas = [];
    for (final entrada in widget.analisis.entradas) {
      // Las opcionales empiezan en "ninguna"; las obligatorias, sin elegir.
      _columnasElegidas.add(entrada.opcional ? sinVariable : null);
    }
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
            const SizedBox(height: 8),
            PreguntaDeEjemplo(pregunta: widget.analisis.ejemplo),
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
          icon: Icon(widget.esGrafica ? Icons.insert_chart_outlined : Icons.play_arrow_rounded),
          label: Text(widget.esGrafica ? 'Crear gráfica' : 'Ejecutar'),
          onPressed: _todoElegido ? _ejecutar : null,
        ),
      ],
    );
  }

  Widget _selectorDeVariable(Dataset datos, int indiceEntrada) {
    final entrada = widget.analisis.entradas[indiceEntrada];

    final opciones = <DropdownMenuItem<int>>[];

    // Las entradas opcionales se pueden dejar vacías.
    if (entrada.opcional) {
      opciones.add(const DropdownMenuItem(
        value: sinVariable,
        child: Text('(ninguna)', style: TextStyle(color: ColoresUcal.textoSuave)),
      ));
    }

    // Solo ofrecemos las variables que sirven para esta entrada.
    for (var columna = 0; columna < datos.cantidadDeVariables; columna++) {
      final variable = datos.variables[columna];
      if (variableEsCompatible(entrada, variable)) {
        opciones.add(DropdownMenuItem(value: columna, child: Text(variable.nombreVisible)));
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<int>(
        isExpanded: true, // los textos largos se cortan con … en vez de salirse
        initialValue: _columnasElegidas[indiceEntrada],
        hint: const Text('Elige una variable…', style: TextStyle(color: ColoresUcal.textoSuave)),
        items: opciones,
        decoration: InputDecoration(
          labelText: entrada.nombre,
          // Si ninguna variable sirve, lo decimos en vez de mostrar una lista vacía.
          helperText: opciones.isEmpty ? 'No tienes variables de este tipo todavía.' : entrada.ayuda,
          helperMaxLines: 2,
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

    final proyecto = context.read<EstadoProyecto>();
    if (widget.esGrafica) {
      proyecto.generarGraficaNueva(widget.analisis.id, columnas);
    } else {
      proyecto.ejecutar(widget.analisis.id, columnas);
    }

    context.read<EstadoNavegacion>().irA(Pagina.resultados);
    Navigator.of(context).pop();
  }
}
