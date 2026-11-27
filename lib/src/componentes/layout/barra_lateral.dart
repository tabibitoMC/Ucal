// Barra lateral oscura con el logo y el menú de pantallas.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_navegacion.dart';
import '../../tema/colores.dart';

class _OpcionMenu {
  final Pagina pagina;
  final String texto;
  final String pista; // mini descripción en gris debajo del nombre
  final IconData icono;

  const _OpcionMenu(this.pagina, this.texto, this.pista, this.icono);
}

/// Una sección del menú con su título. Están numeradas en el orden en que
/// se usa la app: primero los datos, luego analizar, al final ver resultados.
class _SeccionMenu {
  final String titulo;
  final List<_OpcionMenu> opciones;

  const _SeccionMenu(this.titulo, this.opciones);
}

const _secciones = [
  _SeccionMenu('', [
    _OpcionMenu(Pagina.inicio, 'Inicio', 'resumen y primeros pasos', Icons.dashboard_outlined),
  ]),
  _SeccionMenu('1 · TUS DATOS', [
    _OpcionMenu(Pagina.datos, 'Vista de datos', 'escribe o importa la tabla', Icons.grid_on_outlined),
    _OpcionMenu(Pagina.variables, 'Vista de variables', 'qué significa cada columna', Icons.view_column_outlined),
  ]),
  _SeccionMenu('2 · ANALIZAR', [
    _OpcionMenu(Pagina.analisis, 'Estadísticas', 'promedios, pruebas t, correlación', Icons.functions),
    _OpcionMenu(Pagina.graficas, 'Gráficas', 'barras, pastel, histograma…', Icons.pie_chart_outline),
  ]),
  _SeccionMenu('3 · VER', [
    _OpcionMenu(Pagina.resultados, 'Resultados', 'tablas, gráficas y solución', Icons.insert_chart_outlined),
  ]),
];

class BarraLateral extends StatelessWidget {
  /// En celular, la barra va dentro de un Drawer y hay que cerrarlo al elegir.
  final bool cerrarAlElegir;

  const BarraLateral({super.key, this.cerrarAlElegir = false});

  @override
  Widget build(BuildContext context) {
    final navegacion = context.watch<EstadoNavegacion>();

    return Container(
      width: 250,
      color: ColoresUcal.lateral,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Logo(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 10),
                children: [
                  for (final seccion in _secciones) ...[
                    if (seccion.titulo.isNotEmpty) _TituloSeccion(seccion.titulo),
                    for (final opcion in seccion.opciones)
                      _ElementoMenu(
                        opcion: opcion,
                        seleccionado: navegacion.paginaActual == opcion.pagina,
                        alTocar: () => _elegir(context, opcion.pagina),
                      ),
                  ],
                ],
              ),
            ),
            _ElementoMenu(
              opcion: const _OpcionMenu(Pagina.ajustes, 'Ajustes', 'clave de Gemini', Icons.settings_outlined),
              seleccionado: navegacion.paginaActual == Pagina.ajustes,
              alTocar: () => _elegir(context, Pagina.ajustes),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _elegir(BuildContext context, Pagina pagina) {
    context.read<EstadoNavegacion>().irA(pagina);
    if (cerrarAlElegir) {
      Navigator.of(context).pop();
    }
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      color: ColoresUcal.primario,
      child: const Row(
        children: [
          Icon(Icons.query_stats, color: Colors.white),
          SizedBox(width: 10),
          Text(
            'Ucal',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              'Estadística',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  final String texto;
  const _TituloSeccion(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 8, 20, 8),
      child: Text(
        texto,
        style: const TextStyle(
          color: Color(0xFF5E687C),
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _ElementoMenu extends StatelessWidget {
  final _OpcionMenu opcion;
  final bool seleccionado;
  final VoidCallback alTocar;

  const _ElementoMenu({
    required this.opcion,
    required this.seleccionado,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final color = seleccionado ? Colors.white : ColoresUcal.lateralTexto;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: seleccionado ? ColoresUcal.lateralHover : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          hoverColor: ColoresUcal.lateralHover,
          onTap: alTocar,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border(
                left: BorderSide(
                  color: seleccionado ? ColoresUcal.primario : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(opcion.icono, size: 20, color: seleccionado ? ColoresUcal.primario : color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        opcion.texto,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: color,
                          fontWeight: seleccionado ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                      Text(
                        opcion.pista,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Color(0xFF6B758A), fontSize: 11),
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
