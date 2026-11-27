// Diálogo para crear una variable nueva, explicando cada campo con ejemplos.
// Reemplaza al antiguo "VAR1" que aparecía sin explicación.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_proyecto.dart';
import '../../guia/textos_guia.dart';
import '../../tema/colores.dart';

Future<void> mostrarDialogoNuevaVariable(BuildContext context) {
  return showDialog(
    context: context,
    builder: (_) => const _DialogoNuevaVariable(),
  );
}

class _DialogoNuevaVariable extends StatefulWidget {
  const _DialogoNuevaVariable();

  @override
  State<_DialogoNuevaVariable> createState() => _DialogoNuevaVariableState();
}

class _DialogoNuevaVariableState extends State<_DialogoNuevaVariable> {
  final _nombre = TextEditingController();
  final _etiqueta = TextEditingController();
  TipoVariable _tipo = TipoVariable.numerica;
  NivelMedida _nivel = NivelMedida.escala;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _etiqueta.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nueva variable'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Una variable es una columna de tu tabla: algo que mediste en cada caso.',
                style: TextStyle(color: ColoresUcal.textoSuave),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _nombre,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'ej: nota_final',
                  helperText: 'Corto y sin espacios. Es el título de la columna.',
                  errorText: _error,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _etiqueta,
                decoration: const InputDecoration(
                  labelText: 'Etiqueta (opcional)',
                  hintText: 'ej: Nota del examen final (0 a 20)',
                  helperText: 'La descripción completa que saldrá en tablas y gráficas.',
                ),
              ),
              const SizedBox(height: 20),
              const _Subtitulo('¿Qué tipo de dato es?'),
              _OpcionExplicada(
                explicacion: explicacionesDeTipo['numerica']!,
                seleccionada: _tipo == TipoVariable.numerica,
                alElegir: () => setState(() => _tipo = TipoVariable.numerica),
              ),
              _OpcionExplicada(
                explicacion: explicacionesDeTipo['texto']!,
                seleccionada: _tipo == TipoVariable.texto,
                alElegir: () => setState(() {
                  _tipo = TipoVariable.texto;
                  _nivel = NivelMedida.nominal; // un texto no puede ser escala
                }),
              ),
              const SizedBox(height: 16),
              const _Subtitulo('¿Cómo se mide?'),
              for (final nivel in NivelMedida.values)
                _OpcionExplicada(
                  explicacion: explicacionesDeNivel[nivel.name]!,
                  seleccionada: _nivel == nivel,
                  // Un texto solo puede ser nominal u ordinal.
                  habilitada: !(_tipo == TipoVariable.texto && nivel == NivelMedida.escala),
                  alElegir: () => setState(() => _nivel = nivel),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _crear,
          child: const Text('Crear variable'),
        ),
      ],
    );
  }

  void _crear() {
    // Los espacios se cambian por "_" (ej: "nota final" -> "nota_final").
    final nombre = _nombre.text.trim().replaceAll(' ', '_');
    final proyecto = context.read<EstadoProyecto>();

    if (nombre.isEmpty) {
      setState(() => _error = 'Escribe un nombre. Ej: edad');
      return;
    }
    if (proyecto.datos.indiceDeVariable(nombre) != -1) {
      setState(() => _error = 'Ya existe una variable con ese nombre');
      return;
    }

    proyecto.agregarVariable(Variable(
      nombre: nombre,
      etiqueta: _etiqueta.text.trim(),
      tipo: _tipo,
      nivel: _nivel,
    ));
    Navigator.of(context).pop();
  }
}

class _Subtitulo extends StatelessWidget {
  final String texto;
  const _Subtitulo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(texto, style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }
}

/// Una opción seleccionable con su explicación y un ejemplo en gris.
class _OpcionExplicada extends StatelessWidget {
  final ExplicacionOpcion explicacion;
  final bool seleccionada;
  final bool habilitada;
  final VoidCallback alElegir;

  const _OpcionExplicada({
    required this.explicacion,
    required this.seleccionada,
    required this.alElegir,
    this.habilitada = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorBorde = seleccionada ? ColoresUcal.primario : ColoresUcal.borde;

    return Opacity(
      opacity: habilitada ? 1 : 0.4,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: habilitada ? alElegir : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: seleccionada ? ColoresUcal.primarioSuave : null,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colorBorde, width: seleccionada ? 1.5 : 1),
            ),
            child: Row(
              children: [
                Icon(
                  seleccionada ? Icons.radio_button_checked : Icons.radio_button_off,
                  size: 20,
                  color: seleccionada ? ColoresUcal.primario : ColoresUcal.textoSuave,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${explicacion.nombre} — ${explicacion.descripcion}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                      Text(
                        'Ej: ${explicacion.ejemplo}',
                        style: const TextStyle(fontSize: 12, color: ColoresUcal.textoSuave),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
