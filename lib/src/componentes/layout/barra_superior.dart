// Barra superior blanca: título de la pantalla, nombre del archivo y botón de Gemini.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_navegacion.dart';
import '../guia/tutorial_pantalla.dart';
import '../../estado/estado_proyecto.dart';
import '../../tema/colores.dart';

const titulosDePagina = {
  Pagina.inicio: 'Inicio',
  Pagina.datos: 'Vista de datos',
  Pagina.variables: 'Vista de variables',
  Pagina.analisis: 'Estadísticas',
  Pagina.graficas: 'Gráficas',
  Pagina.resultados: 'Resultados',
  Pagina.ajustes: 'Ajustes',
};

class BarraSuperior extends StatelessWidget {
  /// En celular se muestra el botón ☰ para abrir el menú.
  final bool mostrarBotonMenu;

  const BarraSuperior({super.key, required this.mostrarBotonMenu});

  @override
  Widget build(BuildContext context) {
    final navegacion = context.watch<EstadoNavegacion>();
    final proyecto = context.watch<EstadoProyecto>();

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: ColoresUcal.tarjeta,
        border: Border(bottom: BorderSide(color: ColoresUcal.borde)),
      ),
      child: Row(
        children: [
          if (mostrarBotonMenu)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          const SizedBox(width: 8),
          // El título se recorta con "…" si la pantalla es angosta.
          Flexible(
            child: Text(
              titulosDePagina[navegacion.paginaActual]!,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(width: 16),
          if (!mostrarBotonMenu) _EtiquetaArchivo(nombre: proyecto.nombreArchivo),
          const Spacer(),
          IconButton(
            tooltip: 'Ayuda: ¿cómo se usa esta pantalla?',
            icon: const Icon(Icons.help_outline, color: ColoresUcal.textoSuave),
            onPressed: () => mostrarTutorial(context, navegacion.paginaActual),
          ),
          // En celular ya está el globo flotante; aquí solo en PC.
          if (!mostrarBotonMenu) ...[
            const SizedBox(width: 4),
            const _BotonGemini(),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _EtiquetaArchivo extends StatelessWidget {
  final String nombre;
  const _EtiquetaArchivo({required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: ColoresUcal.fondo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.description_outlined, size: 15, color: ColoresUcal.textoSuave),
          const SizedBox(width: 6),
          Text(nombre, style: const TextStyle(fontSize: 13, color: ColoresUcal.textoSuave)),
        ],
      ),
    );
  }
}

class _BotonGemini extends StatelessWidget {
  const _BotonGemini();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: ColoresUcal.degradadoGemini,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => context.read<EstadoNavegacion>().alternarAsistente(),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                SizedBox(width: 6),
                Text(
                  'Gemini',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
