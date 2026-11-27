// Vista de variables: nombre, etiqueta, tipo, nivel de medida y
// etiquetas de valor de cada columna (como en SPSS).

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/comunes/estado_vacio.dart';
import '../componentes/comunes/tarjeta.dart';
import '../componentes/variables/dialogo_etiquetas_valor.dart';
import '../estado/estado_proyecto.dart';
import '../tema/colores.dart';

// Ancho de cada columna de la tabla de variables.
const _anchoNombre = 160.0;
const _anchoEtiqueta = 220.0;
const _anchoTipo = 150.0;
const _anchoNivel = 150.0;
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
      return const EstadoVacio(
        icono: Icons.view_column_outlined,
        titulo: 'No hay variables',
        mensaje: 'Importa datos o crea variables desde la Vista de datos.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Tarjeta(
          titulo: '${variables.length} variables',
          accion: TextButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Nueva variable'),
            onPressed: proyecto.agregarVariable,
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
    const estilo = TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5, color: ColoresUcal.textoSuave);

    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          SizedBox(width: 40, child: Text('#', style: estilo)),
          SizedBox(width: _anchoNombre, child: Text('Nombre', style: estilo)),
          SizedBox(width: _anchoEtiqueta, child: Text('Etiqueta', style: estilo)),
          SizedBox(width: _anchoTipo, child: Text('Tipo', style: estilo)),
          SizedBox(width: _anchoNivel, child: Text('Nivel de medida', style: estilo)),
          SizedBox(width: _anchoValores, child: Text('Valores', style: estilo)),
        ],
      ),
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
            child: TextFormField(
              initialValue: variable.nombre,
              style: _estiloCampo,
              onChanged: (texto) {
                variable.nombre = texto.trim();
                proyecto.avisarCambioDeVariable();
              },
            ),
          ),
          _Celda(
            ancho: _anchoEtiqueta,
            child: TextFormField(
              initialValue: variable.etiqueta,
              style: _estiloCampo,
              decoration: const InputDecoration(hintText: 'Descripción'),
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
              style: _estiloCampo,
              items: const [
                DropdownMenuItem(value: TipoVariable.numerica, child: Text('Numérica')),
                DropdownMenuItem(value: TipoVariable.texto, child: Text('Texto')),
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
              style: _estiloCampo,
              items: const [
                DropdownMenuItem(value: NivelMedida.nominal, child: Text('Nominal')),
                DropdownMenuItem(value: NivelMedida.ordinal, child: Text('Ordinal')),
                DropdownMenuItem(value: NivelMedida.escala, child: Text('Escala')),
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
                    ? 'Ninguno'
                    : '${variable.etiquetasDeValor.length} etiquetas',
              ),
            ),
          ),
          IconButton(
            tooltip: 'Eliminar variable',
            icon: const Icon(Icons.delete_outline, color: ColoresUcal.textoSuave),
            onPressed: () => proyecto.eliminarVariable(columna),
          ),
        ],
      ),
    );
  }
}

class _Celda extends StatelessWidget {
  final double ancho;
  final Widget child;

  const _Celda({required this.ancho, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ancho,
      padding: const EdgeInsets.only(right: 10),
      child: child,
    );
  }
}
