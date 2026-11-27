// Vista de datos: barra de herramientas + la tabla.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/comunes/estado_vacio.dart';
import '../componentes/grilla/grilla_datos.dart';
import '../estado/estado_asistente.dart';
import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';
import '../servicios/importar_con_mensajes.dart';
import '../tema/colores.dart';
import '../tema/tema_ucal.dart';

class PantallaDatos extends StatelessWidget {
  const PantallaDatos({super.key});

  @override
  Widget build(BuildContext context) {
    final proyecto = context.watch<EstadoProyecto>();

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _BarraHerramientas(),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: ColoresUcal.tarjeta,
                borderRadius: BorderRadius.circular(radioTarjeta),
                border: Border.all(color: ColoresUcal.borde),
              ),
              clipBehavior: Clip.antiAlias,
              child: proyecto.datos.estaVacio ? const _TablaVacia() : const GrillaDatos(),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarraHerramientas extends StatelessWidget {
  const _BarraHerramientas();

  @override
  Widget build(BuildContext context) {
    final proyecto = context.watch<EstadoProyecto>();
    final hayResaltados = proyecto.celdasResaltadas.isNotEmpty;

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        FilledButton.icon(
          icon: const Icon(Icons.upload_file, size: 18),
          label: const Text('Importar'),
          onPressed: () => importarArchivoConMensajes(context),
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.view_column_outlined, size: 18),
          label: const Text('Variable'),
          onPressed: proyecto.agregarVariable,
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.table_rows_outlined, size: 18),
          label: const Text('Fila'),
          onPressed: proyecto.datos.estaVacio ? null : proyecto.agregarFila,
        ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: ColoresUcal.geminiAzul),
          icon: const Icon(Icons.auto_awesome, size: 18),
          label: const Text('Autollenar'),
          onPressed: () => _abrirModo(context, ModoAsistente.autollenado),
        ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: ColoresUcal.geminiAzul),
          icon: const Icon(Icons.tips_and_updates_outlined, size: 18),
          label: const Text('Pedir consejos'),
          onPressed: () => _abrirModo(context, ModoAsistente.consejos),
        ),
        if (hayResaltados)
          TextButton.icon(
            icon: const Icon(Icons.layers_clear_outlined, size: 18),
            label: const Text('Quitar marcas'),
            onPressed: proyecto.limpiarResaltados,
          ),
      ],
    );
  }

  void _abrirModo(BuildContext context, ModoAsistente modo) {
    context.read<EstadoAsistente>().cambiarModo(modo);
    context.read<EstadoNavegacion>().abrirAsistente();
  }
}

class _TablaVacia extends StatelessWidget {
  const _TablaVacia();

  @override
  Widget build(BuildContext context) {
    return EstadoVacio(
      icono: Icons.grid_on_outlined,
      titulo: 'Tu tabla está vacía',
      mensaje: 'Importa un archivo, deja que Gemini la llene, '
          'o agrega una variable y empieza a escribir.',
      accion: FilledButton.icon(
        icon: const Icon(Icons.add),
        label: const Text('Agregar primera variable'),
        onPressed: () {
          final proyecto = context.read<EstadoProyecto>();
          proyecto.agregarVariable();
          proyecto.agregarFila();
        },
      ),
    );
  }
}
