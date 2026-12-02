// Barra lateral color tinta con el logo y el menú.
//
// El menú se dibuja como un "riel" de 3 pasos unidos por una línea
// (Tus datos -> Analizar -> Ver), porque así se usa la app: el usuario ve
// en qué paso está. La pantalla actual se marca con color de resaltador.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_navegacion.dart';
import '../../tema/colores.dart';

class _OpcionMenu {
  final Pagina pagina;
  final String texto;
  final String pista; // mini descripción debajo del nombre

  const _OpcionMenu(this.pagina, this.texto, this.pista);
}

/// Un paso del riel, con sus pantallas.
class _PasoMenu {
  final String titulo;
  final List<_OpcionMenu> opciones;

  const _PasoMenu(this.titulo, this.opciones);

  bool contiene(Pagina pagina) {
    return opciones.any((opcion) => opcion.pagina == pagina);
  }
}

const _pasos = [
  _PasoMenu('Tus datos', [
    _OpcionMenu(Pagina.datos, 'Vista de datos', 'escribe o importa la tabla'),
    _OpcionMenu(Pagina.variables, 'Vista de variables', 'qué significa cada columna'),
  ]),
  _PasoMenu('Analizar', [
    _OpcionMenu(Pagina.analisis, 'Estadísticas', 'tablas, medidas y pruebas'),
    _OpcionMenu(Pagina.graficas, 'Gráficas', 'barras, histograma, ojiva…'),
    _OpcionMenu(Pagina.probabilidad, 'Probabilidad', 'binomial, Poisson, normal'),
  ]),
  _PasoMenu('Ver', [
    _OpcionMenu(Pagina.resultados, 'Resultados', 'tablas, gráficas y solución'),
  ]),
];

class BarraLateral extends StatelessWidget {
  /// En celular, la barra va dentro de un Drawer y hay que cerrarlo al elegir.
  final bool cerrarAlElegir;

  const BarraLateral({super.key, this.cerrarAlElegir = false});

  @override
  Widget build(BuildContext context) {
    final actual = context.watch<EstadoNavegacion>().paginaActual;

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
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
                children: [
                  _OpcionSuelta(
                    texto: 'Inicio',
                    icono: Icons.home_outlined,
                    seleccionada: actual == Pagina.inicio,
                    alTocar: () => _elegir(context, Pagina.inicio),
                  ),
                  const SizedBox(height: 18),
                  for (var i = 0; i < _pasos.length; i++)
                    _PasoDelRiel(
                      numero: i + 1,
                      paso: _pasos[i],
                      esUltimo: i == _pasos.length - 1,
                      actual: actual,
                      alElegir: (pagina) => _elegir(context, pagina),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: _OpcionSuelta(
                texto: 'Ajustes',
                icono: Icons.tune,
                seleccionada: actual == Pagina.ajustes,
                alTocar: () => _elegir(context, Pagina.ajustes),
              ),
            ),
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
    return const Padding(
      padding: EdgeInsets.fromLTRB(24, 22, 20, 22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _MarcaUcal(),
          SizedBox(width: 10),
          Text(
            'Ucal',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              height: 1,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// La marca: tres barras de histograma subiendo, en color resaltador.
class _MarcaUcal extends StatelessWidget {
  const _MarcaUcal();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final alto in const [9.0, 15.0, 22.0])
          Container(
            width: 6,
            height: alto,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(
              color: ColoresUcal.resaltador,
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
      ],
    );
  }
}

/// Un paso del riel: el círculo con su número, la línea que baja hasta el
/// siguiente paso y las pantallas de ese paso.
class _PasoDelRiel extends StatelessWidget {
  final int numero;
  final _PasoMenu paso;
  final bool esUltimo;
  final Pagina actual;
  final ValueChanged<Pagina> alElegir;

  const _PasoDelRiel({
    required this.numero,
    required this.paso,
    required this.esUltimo,
    required this.actual,
    required this.alElegir,
  });

  @override
  Widget build(BuildContext context) {
    final activo = paso.contiene(actual);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Columna izquierda: círculo y línea.
          SizedBox(
            width: 26,
            child: Column(
              children: [
                _CirculoDelPaso(numero: numero, activo: activo),
                if (!esUltimo)
                  Expanded(
                    child: Container(width: 1.5, color: ColoresUcal.lateralHover),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Columna derecha: título y pantallas.
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: esUltimo ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 26,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        paso.titulo,
                        style: TextStyle(
                          color: activo ? Colors.white : ColoresUcal.lateralTextoSuave,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (final opcion in paso.opciones)
                    _OpcionDelPaso(
                      opcion: opcion,
                      seleccionada: opcion.pagina == actual,
                      alTocar: () => alElegir(opcion.pagina),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CirculoDelPaso extends StatelessWidget {
  final int numero;
  final bool activo;

  const _CirculoDelPaso({required this.numero, required this.activo});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: activo ? ColoresUcal.resaltador : ColoresUcal.lateral,
        border: Border.all(
          color: activo ? ColoresUcal.resaltador : ColoresUcal.lateralTextoSuave,
          width: 1.5,
        ),
      ),
      child: Text(
        '$numero',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: activo ? ColoresUcal.lateral : ColoresUcal.lateralTextoSuave,
        ),
      ),
    );
  }
}

/// Una pantalla dentro de un paso. La elegida se "resalta" como con plumón.
class _OpcionDelPaso extends StatelessWidget {
  final _OpcionMenu opcion;
  final bool seleccionada;
  final VoidCallback alTocar;

  const _OpcionDelPaso({
    required this.opcion,
    required this.seleccionada,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final colorTexto = seleccionada ? ColoresUcal.lateral : ColoresUcal.lateralTexto;
    final colorPista = seleccionada
        ? ColoresUcal.lateral.withValues(alpha: 0.7)
        : ColoresUcal.lateralTextoSuave;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          hoverColor: ColoresUcal.lateralHover,
          onTap: alTocar,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: seleccionada ? ColoresUcal.resaltador : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  opcion.texto,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colorTexto,
                    fontWeight: seleccionada ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
                Text(
                  opcion.pista,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colorPista, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Inicio y Ajustes: fuera del riel porque no son pasos.
class _OpcionSuelta extends StatelessWidget {
  final String texto;
  final IconData icono;
  final bool seleccionada;
  final VoidCallback alTocar;

  const _OpcionSuelta({
    required this.texto,
    required this.icono,
    required this.seleccionada,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final color = seleccionada ? ColoresUcal.lateral : ColoresUcal.lateralTexto;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        hoverColor: ColoresUcal.lateralHover,
        onTap: alTocar,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: seleccionada ? ColoresUcal.resaltador : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              SizedBox(width: 26, child: Icon(icono, size: 19, color: color)),
              const SizedBox(width: 10),
              Text(
                texto,
                style: TextStyle(
                  color: color,
                  fontWeight: seleccionada ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
