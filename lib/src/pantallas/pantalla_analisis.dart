// Pantalla "Estadísticas": tarjetas con los análisis del catálogo, agrupadas por categoría.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/analisis/dialogo_analisis.dart';
import '../componentes/comunes/estado_vacio.dart';
import '../componentes/guia/descripcion_pantalla.dart';
import '../componentes/guia/pregunta_de_ejemplo.dart';
import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';
import '../tema/colores.dart';
import '../tema/tema_ucal.dart';

const _iconosPorAnalisis = {
  'descriptivos': Icons.query_stats,
  'frecuencias': Icons.bar_chart,
  'prueba_t': Icons.compare_arrows,
  'correlacion': Icons.scatter_plot_outlined,
  'anova': Icons.stacked_bar_chart,
  'chi_cuadrado': Icons.grid_view,
};

const _coloresPorCategoria = {
  'Descriptiva': ColoresUcal.primario,
  'Comparar medias': ColoresUcal.violeta,
  'Relaciones': ColoresUcal.ambar,
};

class PantallaAnalisis extends StatelessWidget {
  const PantallaAnalisis({super.key});

  @override
  Widget build(BuildContext context) {
    final datos = context.watch<EstadoProyecto>().datos;

    if (datos.estaVacio) {
      return EstadoVacio(
        icono: Icons.functions,
        titulo: 'Primero necesitas datos',
        mensaje: 'Carga o escribe datos en la Vista de datos para poder analizarlos.',
        accion: FilledButton(
          onPressed: () => context.read<EstadoNavegacion>().irA(Pagina.datos),
          child: const Text('Ir a la Vista de datos'),
        ),
      );
    }

    // Agrupamos los análisis por categoría, en el orden del catálogo.
    final porCategoria = <String, List<DefinicionAnalisis>>{};
    for (final analisis in catalogoDeAnalisis) {
      porCategoria.putIfAbsent(analisis.categoria, () => []);
      porCategoria[analisis.categoria]!.add(analisis);
    }

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const DescripcionPantalla(pagina: Pagina.analisis),
        const SizedBox(height: 22),
        for (final categoria in porCategoria.keys) ...[
          Text(categoria, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final analisis in porCategoria[categoria]!)
                _TarjetaAnalisis(
                  analisis: analisis,
                  color: _coloresPorCategoria[categoria] ?? ColoresUcal.primario,
                ),
            ],
          ),
          const SizedBox(height: 28),
        ],
      ],
    );
  }
}

class _TarjetaAnalisis extends StatelessWidget {
  final DefinicionAnalisis analisis;
  final Color color;

  const _TarjetaAnalisis({required this.analisis, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Material(
        color: ColoresUcal.tarjeta,
        borderRadius: BorderRadius.circular(radioTarjeta),
        child: InkWell(
          borderRadius: BorderRadius.circular(radioTarjeta),
          onTap: () => mostrarDialogoAnalisis(context, analisis),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radioTarjeta),
              border: Border.all(color: ColoresUcal.borde),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_iconosPorAnalisis[analisis.id] ?? Icons.functions, color: color),
                ),
                const SizedBox(height: 14),
                Text(analisis.nombre, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                  analisis.descripcion,
                  style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 13, height: 1.35),
                ),
                const SizedBox(height: 10),
                PreguntaDeEjemplo(pregunta: analisis.ejemplo),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
