// Vista de variables: nombre, etiqueta, tipo, nivel de medida y
// etiquetas de valor de cada columna (como en SPSS).

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/comunes/estado_vacio.dart';
import '../componentes/comunes/tarjeta.dart';
import '../componentes/guia/descripcion_pantalla.dart';
import '../componentes/variables/dialogo_etiquetas_valor.dart';
import '../componentes/variables/dialogo_nueva_variable.dart';
import '../estado/estado_navegacion.dart';
import '../guia/textos_guia.dart';
import '../estado/estado_proyecto.dart';
import '../tema/colores.dart';

// Ancho de cada columna de la tabla de variables.
const _anchoNombre = 160.0;
const _anchoEtiqueta = 220.0;
const _anchoTipo = 150.0;
const _anchoNivel = 210.0;
const _anchoValores = 150.0;
const _anchoAcciones = 50.0;
// Texto normal (no negrita) dentro de los campos.
const _estiloCampo = TextStyle(fontSize: 14, color: ColoresUcal.texto);

const _anchoTotal =
    _anchoNombre + _anchoEtiqueta + _anchoTipo + _anchoNivel + _anchoValores + _anchoAcciones + 50;

class PantallaVariables extends StatelessWidget {
  const PantallaVariables({super.key});

  @override
  Widget build(BuildContext context) {
    final proyecto = context.watch<EstadoProyecto>();
    final variables = proyecto.datos.variables;

    if (variables.isEmpty) {
      return EstadoVacio(
        icono: Icons.view_column_outlined,
        titulo: 'Todavía no hay variables',
        mensaje:
            'Las variables son las columnas de tu tabla (ej: edad, nota, sexo).\n'
            'Créalas aquí o importa un archivo en la Vista de datos.',
        accion: FilledButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Crear la primera variable'),
          onPressed: () => mostrarDialogoNuevaVariable(context),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const DescripcionPantalla(pagina: Pagina.variables),
        const SizedBox(height: 16),
        Tarjeta(
          titulo: '${variables.length} variables',
          accion: TextButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Nueva variable'),
            onPressed: () => mostrarDialogoNuevaVariable(context),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: _anchoTotal,
              child: Column(
                children: [
                  const _Encabezados(),
                  const Divider(height: 1),
                  for (var i = 0; i < variables.length; i++)
                    _FilaVariable(
                      // La llave hace que Flutter no confunda filas al borrar una.
                      key: ObjectKey(variables[i]),
                      columna: i,
                      variable: variables[i],
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Encabezados extends StatelessWidget {
  const _Encabezados();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 40, child: _TituloColumna('#', '')),
          SizedBox(width: _anchoNombre, child: _TituloColumna('Nombre', 'corto, sin espacios')),
          SizedBox(width: _anchoEtiqueta, child: _TituloColumna('Etiqueta', 'qué significa, en palabras')),
          SizedBox(width: _anchoTipo, child: _TituloColumna('Tipo', 'número o texto')),
          SizedBox(width: _anchoNivel, child: _TituloColumna('Nivel de medida', 'cómo se mide')),
          SizedBox(width: _anchoValores, child: _TituloColumna('Valores', 'qué es cada código')),
        ],
      ),
    );
  }
}

/// Título de columna con una mini explicación en gris debajo.
class _TituloColumna extends StatelessWidget {
  final String titulo;
  final String explicacion;

  const _TituloColumna(this.titulo, this.explicacion);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5, color: ColoresUcal.texto),
        ),
        if (explicacion.isNotEmpty)
          Text(explicacion, style: const TextStyle(fontSize: 11, color: ColoresUcal.textoSuave)),
      ],
    );
  }
}

class _FilaVariable extends StatelessWidget {
  final int columna;
  final Variable variable;

  const _FilaVariable({super.key, required this.columna, required this.variable});

  @override
  Widget build(BuildContext context) {
    final proyecto = context.read<EstadoProyecto>();

    // El "style" de un desplegable reemplaza la fuente de la app en vez de
    // heredarla, así que partimos del estilo del tema.
    final estiloDesplegable = Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 14);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: ColoresUcal.borde, width: 0.6)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text('${columna + 1}', style: const TextStyle(color: ColoresUcal.textoSuave)),
          ),
          _Celda(
            ancho: _anchoNombre,
            child: _CampoNombre(variable: variable),
          ),
          _Celda(
            ancho: _anchoEtiqueta,
            child: TextFormField(
              initialValue: variable.etiqueta,
              style: _estiloCampo,
              decoration: const InputDecoration(hintText: 'Describe la columna'),
              onChanged: (texto) {
                variable.etiqueta = texto.trim();
                proyecto.avisarCambioDeVariable();
              },
            ),
          ),
          _Celda(
            ancho: _anchoTipo,
            child: DropdownButtonFormField<TipoVariable>(
              isExpanded: true, // si el texto no cabe, se recorta en vez de desbordar
              initialValue: variable.tipo,
              style: estiloDesplegable,
              items: [
                for (final tipo in TipoVariable.values)
                  DropdownMenuItem(
                    value: tipo,
                    child: Tooltip(
                      message: explicacionesDeTipo[tipo.name]!.descripcion,
                      child: Text(explicacionesDeTipo[tipo.name]!.nombre),
                    ),
                  ),
              ],
              onChanged: (tipo) {
                variable.tipo = tipo!;
                proyecto.avisarCambioDeVariable();
              },
            ),
          ),
          _Celda(
            ancho: _anchoNivel,
            child: DropdownButtonFormField<NivelMedida>(
              isExpanded: true, // si el texto no cabe, se recorta en vez de desbordar
              initialValue: variable.nivel,
              style: estiloDesplegable,
              // En la lista desplegable se ve la explicación; ya elegido, solo el nombre.
              selectedItemBuilder: (context) => [
                for (final nivel in NivelMedida.values)
                  Text(explicacionesDeNivel[nivel.name]!.nombre, style: _estiloCampo),
              ],
              items: [
                for (final nivel in NivelMedida.values)
                  DropdownMenuItem(
                    value: nivel,
                    child: _OpcionNivel(nivel: nivel),
                  ),
              ],
              onChanged: (nivel) {
                variable.nivel = nivel!;
                proyecto.avisarCambioDeVariable();
              },
            ),
          ),
          _Celda(
            ancho: _anchoValores,
            child: OutlinedButton(
              onPressed: () => mostrarDialogoEtiquetasValor(context, variable),
              child: Text(
                variable.etiquetasDeValor.isEmpty
                    ? 'Agregar códigos'
                    : '${variable.etiquetasDeValor.length} etiquetas',
              ),
            ),
          ),
          IconButton(
            tooltip: 'Eliminar variable',
            icon: const Icon(Icons.delete_outline, color: ColoresUcal.textoSuave),
            onPressed: () => _confirmarEliminar(context, proyecto),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarEliminar(BuildContext context, EstadoProyecto proyecto) async {
    final llenas = proyecto.datos.columnaComoTexto(columna).length;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contextoDialogo) => AlertDialog(
        title: Text('¿Eliminar "${variable.nombre}"?'),
        content: Text('Se borrará la columna completa, con sus $llenas datos. No se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contextoDialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ColoresUcal.coral),
            onPressed: () => Navigator.of(contextoDialogo).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmado == true) {
      proyecto.eliminarVariable(columna);
    }
  }
}

class _Celda extends StatelessWidget {
  final double ancho;
  final Widget child;

  const _Celda({required this.ancho, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(width: ancho, padding: const EdgeInsets.only(right: 10), child: child);
  }
}

/// Opción del desplegable de nivel: nombre + descripción + ejemplo.
class _OpcionNivel extends StatelessWidget {
  final NivelMedida nivel;
  const _OpcionNivel({required this.nivel});

  @override
  Widget build(BuildContext context) {
    final explicacion = explicacionesDeNivel[nivel.name]!;

    return Tooltip(
      message: 'Ej: ${explicacion.ejemplo}',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(explicacion.nombre, style: _estiloCampo),
          Text(
            explicacion.descripcion,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: ColoresUcal.textoSuave),
          ),
        ],
      ),
    );
  }
}

/// Campo para cambiar el nombre de una variable, con validación:
/// no vacío, sin repetir y sin espacios (se cambian por "_").
class _CampoNombre extends StatefulWidget {
  final Variable variable;
  const _CampoNombre({required this.variable});

  @override
  State<_CampoNombre> createState() => _CampoNombreState();
}

class _CampoNombreState extends State<_CampoNombre> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: widget.variable.nombre,
      style: _estiloCampo,
      decoration: InputDecoration(hintText: 'ej: nota_final', errorText: _error),
      onChanged: _alCambiar,
    );
  }

  void _alCambiar(String texto) {
    final proyecto = context.read<EstadoProyecto>();
    final nombre = texto.trim().replaceAll(' ', '_');

    String? error;
    if (nombre.isEmpty) {
      error = 'No puede quedar vacío';
    } else {
      final posicion = proyecto.datos.indiceDeVariable(nombre);
      final esOtraVariable = posicion != -1 && proyecto.datos.variables[posicion] != widget.variable;
      if (esOtraVariable) {
        error = 'Ya existe';
      }
    }

    setState(() => _error = error);

    // Solo se aplica si es válido; mientras tanto la variable conserva su nombre.
    if (error == null) {
      widget.variable.nombre = nombre;
      proyecto.avisarCambioDeVariable();
    }
  }
}
