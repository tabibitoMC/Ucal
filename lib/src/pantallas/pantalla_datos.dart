// Vista de datos: descripción, barra de herramientas agrupada y la tabla.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/grilla/grilla_datos.dart';
import '../componentes/guia/descripcion_pantalla.dart';
import '../componentes/variables/dialogo_agrupar_rangos.dart';
import '../componentes/variables/dialogo_calcular_variable.dart';
import '../componentes/variables/dialogo_nueva_variable.dart';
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
          const DescripcionPantalla(pagina: Pagina.datos),
          const SizedBox(height: 14),
          if (!proyecto.datos.estaVacio) ...[
            const _BarraHerramientas(),
            const SizedBox(height: 14),
          ],
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: ColoresUcal.tarjeta,
                borderRadius: BorderRadius.circular(radioTarjeta),
                border: Border.all(color: ColoresUcal.borde),
              ),
              clipBehavior: Clip.antiAlias,
              child: proyecto.datos.estaVacio ? const _TresFormasDeEmpezar() : const GrillaDatos(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botones agrupados por para qué sirven, cada grupo con su título pequeño.
class _BarraHerramientas extends StatelessWidget {
  const _BarraHerramientas();

  @override
  Widget build(BuildContext context) {
    final proyecto = context.watch<EstadoProyecto>();
    final hayResaltados = proyecto.celdasResaltadas.isNotEmpty;

    final grupos = [
        _GrupoDeBotones(
          titulo: 'Llenar la tabla',
          botones: [
            OutlinedButton.icon(
              icon: const Icon(Icons.upload_file, size: 18),
              label: const Text('Importar Excel/CSV'),
              onPressed: () => importarArchivoConMensajes(context),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.view_column_outlined, size: 18),
              label: const Text('Nueva variable'),
              onPressed: () => mostrarDialogoNuevaVariable(context),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.table_rows_outlined, size: 18),
              label: const Text('Nueva fila'),
              onPressed: proyecto.agregarFila,
            ),
          ],
        ),
        _GrupoDeBotones(
          titulo: 'Transformar',
          botones: [
            OutlinedButton.icon(
              icon: const Icon(Icons.functions, size: 18),
              label: const Text('Calcular variable'),
              onPressed: () => mostrarDialogoCalcularVariable(context),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.segment, size: 18),
              label: const Text('Agrupar en rangos'),
              onPressed: () => mostrarDialogoAgruparEnRangos(context),
            ),
          ],
        ),
        _GrupoDeBotones(
          titulo: 'Ayuda de Gemini',
          botones: [
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: ColoresUcal.geminiAzul),
              icon: const Icon(Icons.auto_awesome, size: 18),
              label: const Text('Autollenar'),
              onPressed: () => _abrirModo(context, ModoAsistente.autollenado),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: ColoresUcal.geminiAzul),
              icon: const Icon(Icons.tips_and_updates_outlined, size: 18),
              label: const Text('Revisar mis datos'),
              onPressed: () => _abrirModo(context, ModoAsistente.consejos),
            ),
            if (hayResaltados)
              TextButton.icon(
                icon: const Icon(Icons.layers_clear_outlined, size: 18),
                label: const Text('Quitar marcas'),
                onPressed: proyecto.limpiarResaltados,
              ),
          ],
        ),
        _GrupoDeBotones(
          titulo: 'Siguiente paso',
          botones: [
            FilledButton.icon(
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Revisar variables'),
              onPressed: () => context.read<EstadoNavegacion>().irA(Pagina.variables),
            ),
          ],
        ),
    ];

    // En celular los grupos van en una sola fila que se desliza de lado,
    // para que la tabla conserve casi toda la pantalla.
    if (MediaQuery.sizeOf(context).width < 700) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 20,
          children: grupos,
        ),
      );
    }
    return Wrap(
      spacing: 24,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: grupos,
    );
  }

  void _abrirModo(BuildContext context, ModoAsistente modo) {
    context.read<EstadoAsistente>().cambiarModo(modo);
    context.read<EstadoNavegacion>().abrirAsistente();
  }
}

class _GrupoDeBotones extends StatelessWidget {
  final String titulo;
  final List<Widget> botones;

  const _GrupoDeBotones({required this.titulo, required this.botones});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: ColoresUcal.textoSuave,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: botones),
      ],
    );
  }
}

/// Lo que se ve con la tabla vacía: las tres formas de empezar, explicadas.
class _TresFormasDeEmpezar extends StatelessWidget {
  const _TresFormasDeEmpezar();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tu tabla está vacía', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            const Text(
              '¿Cómo quieres empezar?',
              style: TextStyle(color: ColoresUcal.textoSuave),
            ),
            const SizedBox(height: 22),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                _OpcionInicio(
                  icono: Icons.upload_file,
                  color: ColoresUcal.primario,
                  titulo: 'Importar archivo',
                  texto: 'Tengo un Excel o CSV ordenado: la primera fila tiene los nombres '
                      'y abajo los datos.',
                  alTocar: () => importarArchivoConMensajes(context),
                ),
                _OpcionInicio(
                  icono: Icons.auto_awesome,
                  color: ColoresUcal.geminiAzul,
                  titulo: 'Que Gemini lo llene',
                  texto: 'Mi archivo está desordenado, tiene notas sueltas, o es un PDF o foto.',
                  alTocar: () {
                    context.read<EstadoAsistente>().cambiarModo(ModoAsistente.autollenado);
                    context.read<EstadoNavegacion>().abrirAsistente();
                  },
                ),
                _OpcionInicio(
                  icono: Icons.edit_outlined,
                  color: ColoresUcal.violeta,
                  titulo: 'Escribir a mano',
                  texto: 'Creo mis variables (ej: edad, nota) y escribo los datos yo mismo.',
                  alTocar: () => mostrarDialogoNuevaVariable(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OpcionInicio extends StatelessWidget {
  final IconData icono;
  final Color color;
  final String titulo;
  final String texto;
  final VoidCallback alTocar;

  const _OpcionInicio({
    required this.icono,
    required this.color,
    required this.titulo,
    required this.texto,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      child: Material(
        color: ColoresUcal.fondo,
        borderRadius: BorderRadius.circular(radioTarjeta),
        child: InkWell(
          borderRadius: BorderRadius.circular(radioTarjeta),
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icono, color: color),
                ),
                const SizedBox(height: 12),
                Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                  texto,
                  style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 12.5, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
