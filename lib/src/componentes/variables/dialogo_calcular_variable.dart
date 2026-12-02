// "Calcular variable": crea una columna nueva con una fórmula, ej: (p1 + p2) / 2.
// Mientras se escribe, se muestra cómo quedan las primeras filas (o qué está
// mal en la fórmula), así no hay que adivinar antes de crearla.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_proyecto.dart';
import '../../guia/textos_guia.dart';
import '../../tema/colores.dart';
import '../../tema/tema_ucal.dart';

Future<void> mostrarDialogoCalcularVariable(BuildContext context) {
  return showDialog(context: context, builder: (_) => const _DialogoCalcularVariable());
}

class _DialogoCalcularVariable extends StatefulWidget {
  const _DialogoCalcularVariable();

  @override
  State<_DialogoCalcularVariable> createState() => _DialogoCalcularVariableState();
}

class _DialogoCalcularVariableState extends State<_DialogoCalcularVariable> {
  final _nombre = TextEditingController();
  final _formula = TextEditingController();
  String? _errorNombre;

  @override
  void dispose() {
    _nombre.dispose();
    _formula.dispose();
    super.dispose();
  }

  /// Agrega [texto] donde está el cursor de la fórmula (al tocar una variable o función).
  void _insertar(String texto) {
    final seleccion = _formula.selection;
    final inicio = seleccion.isValid ? seleccion.start : _formula.text.length;
    final fin = seleccion.isValid ? seleccion.end : _formula.text.length;
    final nuevo = _formula.text.replaceRange(inicio, fin, texto);
    _formula.value = TextEditingValue(
      text: nuevo,
      selection: TextSelection.collapsed(offset: inicio + texto.length),
    );
    setState(() {});
  }

  void _crear(Dataset datos) {
    final nombre = _nombre.text.trim();
    final problema = problemaConNombreNuevo(datos, nombre);
    if (problema != null) {
      setState(() => _errorNombre = problema);
      return;
    }

    final ColumnaNueva columna;
    try {
      columna = calcularColumna(datos, _formula.text);
    } on FormatException {
      return; // el error ya se ve en la vista previa
    }

    context.read<EstadoProyecto>().agregarColumnaCalculada(
          Variable(nombre: nombre, etiqueta: _formula.text.trim()),
          columna,
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(columna.filasVacias == 0
          ? 'Se creó "$nombre" al final de la tabla.'
          : 'Se creó "$nombre". ${columna.filasVacias} fila(s) quedaron vacías porque les faltaba un dato.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final datos = context.read<EstadoProyecto>().datos;
    final numericas = [
      for (final variable in datos.variables)
        if (variable.tipo == TipoVariable.numerica) variable.nombre,
    ];

    return AlertDialog(
      title: const Text('Calcular variable'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(ayudaCalcularVariable, style: TextStyle(color: ColoresUcal.textoSuave, height: 1.45)),
              const SizedBox(height: 18),
              TextField(
                controller: _nombre,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Nombre de la variable nueva',
                  hintText: 'promedio',
                  errorText: _errorNombre,
                ),
                onChanged: (_) => setState(() => _errorNombre = null),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _formula,
                style: const TextStyle(fontFeatures: cifrasTabulares),
                decoration: const InputDecoration(labelText: 'Fórmula', hintText: '(p1 + p2) / 2'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),
              _FilaDeFichas(titulo: 'Variables', textos: numericas, alTocar: _insertar),
              const SizedBox(height: 8),
              _FilaDeFichas(
                titulo: 'Signos y funciones',
                textos: ['+', '-', '*', '/', '^', '(', ')', for (final f in funcionesDisponibles.keys) '$f('],
                alTocar: _insertar,
              ),
              const SizedBox(height: 16),
              _VistaPrevia(datos: datos, formula: _formula.text),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        FilledButton(onPressed: () => _crear(datos), child: const Text('Crear variable')),
      ],
    );
  }
}

class _FilaDeFichas extends StatelessWidget {
  final String titulo;
  final List<String> textos;
  final ValueChanged<String> alTocar;

  const _FilaDeFichas({required this.titulo, required this.textos, required this.alTocar});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: const TextStyle(fontSize: 12.5, color: ColoresUcal.textoSuave)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final texto in textos)
              ActionChip(
                label: Text(texto),
                visualDensity: VisualDensity.compact,
                onPressed: () => alTocar(texto),
              ),
          ],
        ),
      ],
    );
  }
}

/// Las primeras 5 filas con el valor calculado, o el error de la fórmula.
class _VistaPrevia extends StatelessWidget {
  final Dataset datos;
  final String formula;

  const _VistaPrevia({required this.datos, required this.formula});

  @override
  Widget build(BuildContext context) {
    if (formula.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    String texto;
    var hayError = false;
    try {
      final columna = calcularColumna(datos, formula);
      final primeras = <String>[];
      for (var i = 0; i < columna.valores.length && i < 5; i++) {
        primeras.add('fila ${i + 1}: ${columna.valores[i].isEmpty ? '(vacía)' : columna.valores[i]}');
      }
      texto = 'Vista previa: ${primeras.join('   ')}';
    } on FormatException catch (error) {
      texto = error.message;
      hayError = true;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: hayError ? ColoresUcal.coral.withValues(alpha: 0.08) : ColoresUcal.primarioSuave,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: hayError ? ColoresUcal.coral : ColoresUcal.primarioOscuro,
          fontFeatures: cifrasTabulares,
        ),
      ),
    );
  }
}
