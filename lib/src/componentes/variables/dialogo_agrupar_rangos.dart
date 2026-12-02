// "Agrupar en rangos": convierte una variable numérica en grupos.
// Ej: edad -> "17 a 18", "19 a 20"… Los rangos vienen sugeridos con Sturges
// (los mismos de la Tabla por intervalos) y se pueden editar.
// La variable nueva guarda códigos 1, 2, 3… con su etiqueta de valor.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_proyecto.dart';
import '../../guia/textos_guia.dart';
import '../../tema/colores.dart';

Future<void> mostrarDialogoAgruparEnRangos(BuildContext context) {
  return showDialog(context: context, builder: (_) => const _DialogoAgrupar());
}

/// Una fila editable del diálogo: desde, hasta y nombre del grupo.
class _FilaDeRango {
  final desde = TextEditingController();
  final hasta = TextEditingController();
  final etiqueta = TextEditingController();

  _FilaDeRango.desde(Rango rango) {
    desde.text = formatearCorto(rango.desde);
    hasta.text = formatearCorto(rango.hasta);
    etiqueta.text = rango.etiqueta;
  }

  _FilaDeRango.vacia();

  /// El rango escrito, o null si desde/hasta no son números.
  Rango? leer() {
    final a = convertirANumero(desde.text.trim());
    final b = convertirANumero(hasta.text.trim());
    if (a == null || b == null) {
      return null;
    }
    final texto = etiqueta.text.trim().isEmpty ? '${desde.text.trim()} a ${hasta.text.trim()}' : etiqueta.text.trim();
    return Rango(a, b, texto);
  }

  void liberar() {
    desde.dispose();
    hasta.dispose();
    etiqueta.dispose();
  }
}

class _DialogoAgrupar extends StatefulWidget {
  const _DialogoAgrupar();

  @override
  State<_DialogoAgrupar> createState() => _DialogoAgruparState();
}

class _DialogoAgruparState extends State<_DialogoAgrupar> {
  int? _columna;
  final _nombre = TextEditingController();
  final _filas = <_FilaDeRango>[];
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    for (final fila in _filas) {
      fila.liberar();
    }
    super.dispose();
  }

  /// Al elegir la variable se proponen los rangos y un nombre.
  void _elegirVariable(Dataset datos, int columna) {
    for (final fila in _filas) {
      fila.liberar();
    }
    _filas.clear();
    for (final rango in rangosSugeridos(datos, columna)) {
      _filas.add(_FilaDeRango.desde(rango));
    }
    setState(() {
      _columna = columna;
      _nombre.text = '${datos.variables[columna].nombre}_grupos';
      _error = null;
    });
  }

  void _crear(Dataset datos) {
    final columna = _columna;
    if (columna == null) {
      setState(() => _error = 'Elige la variable que quieres agrupar.');
      return;
    }
    final nombre = _nombre.text.trim();
    final problema = problemaConNombreNuevo(datos, nombre);
    if (problema != null) {
      setState(() => _error = problema);
      return;
    }

    final rangos = <Rango>[];
    for (final fila in _filas) {
      final rango = fila.leer();
      if (rango == null) {
        setState(() => _error = 'Cada rango necesita "desde" y "hasta" con números.');
        return;
      }
      rangos.add(rango);
    }
    if (rangos.isEmpty) {
      setState(() => _error = 'Agrega al menos un rango.');
      return;
    }

    final resultado = agruparEnRangos(datos, columna, rangos);
    final original = datos.variables[columna];
    context.read<EstadoProyecto>().agregarColumnaCalculada(
          Variable(
            nombre: nombre,
            etiqueta: '${original.nombreVisible} (grupos)',
            nivel: NivelMedida.ordinal,
            etiquetasDeValor: resultado.etiquetasDeValor,
          ),
          resultado,
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(resultado.filasVacias == 0
          ? 'Se creó "$nombre" con ${rangos.length} grupos.'
          : 'Se creó "$nombre". ${resultado.filasVacias} valor(es) no cayeron en ningún rango.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final datos = context.read<EstadoProyecto>().datos;

    return AlertDialog(
      title: const Text('Agrupar en rangos'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(ayudaAgruparEnRangos, style: TextStyle(color: ColoresUcal.textoSuave, height: 1.45)),
              const SizedBox(height: 18),
              DropdownButtonFormField<int>(
                isExpanded: true, // los textos largos se cortan con … en vez de salirse
                initialValue: _columna,
                decoration: const InputDecoration(labelText: 'Variable a agrupar'),
                items: [
                  for (var i = 0; i < datos.variables.length; i++)
                    if (datos.variables[i].tipo == TipoVariable.numerica)
                      DropdownMenuItem(value: i, child: Text(datos.variables[i].nombreVisible)),
                ],
                onChanged: (columna) => columna == null ? null : _elegirVariable(datos, columna),
              ),
              if (_columna != null) ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _nombre,
                  decoration: const InputDecoration(labelText: 'Nombre de la variable nueva'),
                ),
                const SizedBox(height: 16),
                const Text('Rangos (desde y hasta se incluyen)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                for (var i = 0; i < _filas.length; i++) _filaEditable(i),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Agregar rango'),
                    onPressed: () => setState(() => _filas.add(_FilaDeRango.vacia())),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: const TextStyle(color: ColoresUcal.coral)),
              ],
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

  Widget _filaEditable(int indice) {
    final fila = _filas[indice];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 26, child: Text('${indice + 1}', style: const TextStyle(color: ColoresUcal.textoSuave))),
          Expanded(flex: 2, child: _campo(fila.desde, 'Desde')),
          const SizedBox(width: 8),
          Expanded(flex: 2, child: _campo(fila.hasta, 'Hasta')),
          const SizedBox(width: 8),
          Expanded(flex: 3, child: _campo(fila.etiqueta, 'Nombre del grupo')),
          IconButton(
            tooltip: 'Quitar rango',
            icon: const Icon(Icons.close, size: 18),
            onPressed: () => setState(() => _filas.removeAt(indice).liberar()),
          ),
        ],
      ),
    );
  }

  Widget _campo(TextEditingController controlador, String etiqueta) {
    return TextField(
      controller: controlador,
      decoration: InputDecoration(labelText: etiqueta, isDense: true),
    );
  }
}
