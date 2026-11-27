// La tabla de datos (como la "Vista de datos" de SPSS).
//
// - Toca una celda para editarla. Enter guarda y baja a la siguiente fila.
// - Cuando Gemini escribe (modo autollenado), su cursor se ve en la celda
//   donde está tecleando y la tabla se desplaza sola para seguirlo.
// - Las celdas marcadas por un consejo se pintan de color, con el mensaje
//   al pasar el mouse (o mantener presionado en el celular).

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_proyecto.dart';
import '../../tema/colores.dart';
import 'celda_datos.dart';

const anchoColumna = 130.0;
const anchoNumeroFila = 56.0;
const altoFila = 40.0;

class GrillaDatos extends StatefulWidget {
  const GrillaDatos({super.key});

  @override
  State<GrillaDatos> createState() => _GrillaDatosState();
}

class _GrillaDatosState extends State<GrillaDatos> {
  final _scrollHorizontal = ScrollController();
  final _scrollVertical = ScrollController();

  // Celda que el usuario está editando (null = ninguna).
  int? _filaEditando;
  int? _columnaEditando;

  // Para saber si el cursor de Gemini se movió y hay que desplazar la tabla.
  int? _ultimaFilaCursor;
  int? _ultimaColumnaCursor;

  @override
  void dispose() {
    _scrollHorizontal.dispose();
    _scrollVertical.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final proyecto = context.watch<EstadoProyecto>();
    final datos = proyecto.datos;

    _seguirCursorDeGemini(proyecto);

    // Mostramos siempre algunas filas extra vacías, como SPSS.
    final filasVisibles = datos.cantidadDeFilas + 20;
    final anchoTotal = anchoNumeroFila + datos.cantidadDeVariables * anchoColumna;

    return LayoutBuilder(
      builder: (context, limites) {
        final ancho = anchoTotal > limites.maxWidth ? anchoTotal : limites.maxWidth;

        return Scrollbar(
          controller: _scrollHorizontal,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _scrollHorizontal,
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: ancho,
              child: Column(
                children: [
                  _construirEncabezado(datos),
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollVertical,
                      itemExtent: altoFila,
                      itemCount: filasVisibles,
                      itemBuilder: (context, fila) => _construirFila(proyecto, fila),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _construirEncabezado(Dataset datos) {
    return Container(
      height: altoFila + 4,
      decoration: const BoxDecoration(
        color: ColoresUcal.fondo,
        border: Border(bottom: BorderSide(color: ColoresUcal.borde, width: 1.5)),
      ),
      child: Row(
        children: [
          const SizedBox(width: anchoNumeroFila),
          for (final variable in datos.variables)
            Container(
              width: anchoColumna,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Icon(
                    variable.tipo == TipoVariable.numerica ? Icons.tag : Icons.text_fields,
                    size: 14,
                    color: ColoresUcal.primario,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      variable.nombre,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _construirFila(EstadoProyecto proyecto, int fila) {
    final datos = proyecto.datos;
    final filaExiste = fila < datos.cantidadDeFilas;

    return Container(
      decoration: BoxDecoration(
        color: fila.isEven ? ColoresUcal.tarjeta : const Color(0xFFFAFBFD),
        border: const Border(bottom: BorderSide(color: ColoresUcal.borde, width: 0.6)),
      ),
      child: Row(
        children: [
          // Número de fila (empieza en 1, como SPSS).
          Container(
            width: anchoNumeroFila,
            alignment: Alignment.center,
            child: Text(
              '${fila + 1}',
              style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 12),
            ),
          ),
          for (var columna = 0; columna < datos.cantidadDeVariables; columna++)
            CeldaDatos(
              texto: filaExiste ? datos.leerCelda(fila, columna) : '',
              editando: _filaEditando == fila && _columnaEditando == columna,
              cursorIA: _cursorEstaEn(proyecto, fila, columna),
              textoIA: proyecto.textoEscribiendoIA,
              consejo: proyecto.consejoDeCelda(fila, columna),
              alTocar: () => _empezarEdicion(fila, columna),
              alGuardar: (valor) => _guardarEdicion(proyecto, fila, columna, valor),
              alCancelar: _cancelarEdicion,
            ),
        ],
      ),
    );
  }

  bool _cursorEstaEn(EstadoProyecto proyecto, int fila, int columna) {
    return proyecto.filaCursorIA == fila && proyecto.columnaCursorIA == columna;
  }

  // ---------------------------------------------------------------------------
  // Edición manual
  // ---------------------------------------------------------------------------

  void _empezarEdicion(int fila, int columna) {
    setState(() {
      _filaEditando = fila;
      _columnaEditando = columna;
    });
  }

  void _guardarEdicion(EstadoProyecto proyecto, int fila, int columna, String valor) {
    proyecto.escribirCelda(fila, columna, valor);

    // Como en una hoja de cálculo: Enter baja a la siguiente fila.
    setState(() {
      _filaEditando = fila + 1;
      _columnaEditando = columna;
    });
  }

  void _cancelarEdicion() {
    setState(() {
      _filaEditando = null;
      _columnaEditando = null;
    });
  }

  // ---------------------------------------------------------------------------
  // Seguir al cursor de Gemini
  // ---------------------------------------------------------------------------

  void _seguirCursorDeGemini(EstadoProyecto proyecto) {
    final fila = proyecto.filaCursorIA;
    final columna = proyecto.columnaCursorIA;

    final seMovio = fila != _ultimaFilaCursor || columna != _ultimaColumnaCursor;
    if (fila == null || columna == null || !seMovio) {
      return;
    }

    _ultimaFilaCursor = fila;
    _ultimaColumnaCursor = columna;

    // Esperamos a que termine de dibujarse antes de desplazar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _desplazarHastaVer(_scrollVertical, fila * altoFila, altoFila);
      _desplazarHastaVer(
        _scrollHorizontal,
        anchoNumeroFila + columna * anchoColumna,
        anchoColumna,
      );
    });
  }

  /// Mueve el scroll solo si la celda está fuera de la vista.
  void _desplazarHastaVer(ScrollController controlador, double inicio, double tamano) {
    if (!controlador.hasClients) {
      return;
    }

    final posicion = controlador.position;
    final visibleDesde = posicion.pixels;
    final visibleHasta = posicion.pixels + posicion.viewportDimension;

    double? destino;
    if (inicio < visibleDesde) {
      destino = inicio;
    } else if (inicio + tamano > visibleHasta) {
      destino = inicio + tamano - posicion.viewportDimension + 40;
    }

    if (destino == null) {
      return;
    }

    final destinoLimitado = destino.clamp(0.0, posicion.maxScrollExtent);
    controlador.animateTo(
      destinoLimitado,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }
}
