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
import '../../guia/textos_guia.dart';
import 'celda_datos.dart';

const anchoColumna = 130.0;
const anchoNumeroFila = 56.0;
const altoFila = 40.0;
const altoEncabezado = 54.0;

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
      height: altoEncabezado,
      decoration: const BoxDecoration(
        color: ColoresUcal.fondo,
        border: Border(bottom: BorderSide(color: ColoresUcal.borde, width: 1.5)),
      ),
      child: Row(
        children: [
          const SizedBox(width: anchoNumeroFila),
          for (final variable in datos.variables) _EncabezadoColumna(variable: variable),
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
          // Número de fila (empieza en 1, como SPSS). Al tocarlo: menú de la fila.
          _NumeroDeFila(fila: fila, existe: filaExiste),
          for (var columna = 0; columna < datos.cantidadDeVariables; columna++)
            CeldaDatos(
              // Identificador de la celda (lo usan las pruebas automáticas).
              key: ValueKey('celda-$fila-$columna'),
              texto: filaExiste ? datos.leerCelda(fila, columna) : '',
              pista: ejemploParaCelda(datos.variables[columna]),
              editando: _filaEditando == fila && _columnaEditando == columna,
              cursorIA: _cursorEstaEn(proyecto, fila, columna),
              textoIA: proyecto.textoEscribiendoIA,
              consejo: proyecto.consejoDeCelda(fila, columna),
              alTocar: () => _empezarEdicion(fila, columna),
              alGuardar: (valor) => _guardarEdicion(proyecto, fila, columna, valor),
              alGuardarSinMover: (valor) => proyecto.escribirCelda(fila, columna, valor),
              alCancelar: () => _cerrarEdicion(fila, columna),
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

  /// Cierra el campo de la celda (fila, columna), pero solo si sigue siendo
  /// la que se edita. Al tocar otra celda, la anterior pierde el foco y avisa
  /// que se cierra: sin esta revisión cerraría también la nueva.
  void _cerrarEdicion(int fila, int columna) {
    final esLaQueSeEdita = _filaEditando == fila && _columnaEditando == columna;
    if (!esLaQueSeEdita || !mounted) {
      return;
    }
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

/// El título de una columna: nombre en negrita y, debajo en gris pequeño,
/// la etiqueta o el tipo, para que se sepa qué va en esa columna.
class _EncabezadoColumna extends StatelessWidget {
  final Variable variable;

  const _EncabezadoColumna({required this.variable});

  @override
  Widget build(BuildContext context) {
    final esNumerica = variable.tipo == TipoVariable.numerica;

    return Tooltip(
      message: _explicacionCompleta(),
      child: Container(
        width: anchoColumna,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(esNumerica ? Icons.tag : Icons.text_fields, size: 14, color: ColoresUcal.primario),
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
            const SizedBox(height: 2),
            Text(
              _subtitulo(),
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: ColoresUcal.textoSuave),
            ),
          ],
        ),
      ),
    );
  }

  /// Si tiene etiqueta, la etiqueta. Si no, el tipo y nivel: "número · escala".
  String _subtitulo() {
    if (variable.etiqueta.isNotEmpty) {
      return variable.etiqueta;
    }
    final tipo = explicacionesDeTipo[variable.tipo.name]!.nombre.toLowerCase();
    final nivel = explicacionesDeNivel[variable.nivel.name]!.nombre.toLowerCase();
    return '$tipo · $nivel';
  }

  String _explicacionCompleta() {
    final nivel = explicacionesDeNivel[variable.nivel.name]!;
    final lineas = [
      variable.nombreVisible,
      '${nivel.nombre}: ${nivel.descripcion.toLowerCase()}',
    ];
    if (variable.etiquetasDeValor.isNotEmpty) {
      final codigos = <String>[];
      for (final entrada in variable.etiquetasDeValor.entries) {
        codigos.add('${entrada.key} = ${entrada.value}');
      }
      lineas.add('Códigos: ${codigos.join(', ')}');
    }
    return lineas.join('\n');
  }
}

/// Ejemplo gris que aparece dentro de la celda al editarla.
String ejemploParaCelda(Variable variable) {
  // Si tiene códigos, mostramos el primero: "ej: 1 (Hombre)".
  if (variable.etiquetasDeValor.isNotEmpty) {
    final primero = variable.etiquetasDeValor.entries.first;
    return 'ej: ${primero.key} (${primero.value})';
  }
  if (variable.tipo == TipoVariable.texto) {
    return 'escribe un texto';
  }
  return 'escribe un número';
}

enum _AccionFila { insertarArriba, eliminar }

/// El número de la fila. Tocarlo abre un menú para insertar o borrar la fila.
class _NumeroDeFila extends StatelessWidget {
  final int fila;
  final bool existe;

  const _NumeroDeFila({required this.fila, required this.existe});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: anchoNumeroFila,
      child: PopupMenuButton<_AccionFila>(
        tooltip: 'Opciones de la fila ${fila + 1}',
        enabled: existe, // las filas de relleno vacías no tienen menú
        position: PopupMenuPosition.under,
        onSelected: (accion) {
          final proyecto = context.read<EstadoProyecto>();
          if (accion == _AccionFila.insertarArriba) {
            proyecto.insertarFila(fila);
          } else {
            proyecto.eliminarFila(fila);
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: _AccionFila.insertarArriba,
            child: ListTile(
              dense: true,
              leading: Icon(Icons.vertical_align_top),
              title: Text('Insertar fila arriba'),
            ),
          ),
          PopupMenuItem(
            value: _AccionFila.eliminar,
            child: ListTile(
              dense: true,
              leading: Icon(Icons.delete_outline, color: ColoresUcal.coral),
              title: Text('Eliminar esta fila'),
            ),
          ),
        ],
        child: Center(
          child: Text(
            '${fila + 1}',
            style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 12),
          ),
        ),
      ),
    );
  }
}
