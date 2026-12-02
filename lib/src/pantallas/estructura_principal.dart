// Estructura de la app: barra lateral + barra superior + pantalla actual
// + panel del asistente + globo flotante.
//
// En PC (pantalla ancha) la barra lateral está fija y el panel de Gemini se
// abre a la derecha. En celular la barra lateral es un menú deslizable y el
// panel de Gemini ocupa toda la pantalla.

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/asistente/dialogo_clave_api.dart';
import '../componentes/asistente/globo_asistente.dart';
import '../componentes/asistente/panel_asistente.dart';
import '../componentes/comunes/aparecer.dart';
import '../componentes/comunes/fondo_cuadriculado.dart';
import '../componentes/guia/tutorial_pantalla.dart';
import '../componentes/layout/barra_lateral.dart';
import '../componentes/layout/barra_superior.dart';
import '../estado/estado_asistente.dart';
import '../estado/estado_guia.dart';
import '../estado/estado_navegacion.dart';
import '../servicios/archivo_de_proyecto.dart';
import '../tema/colores.dart';
import '../tema/movimiento.dart';
import 'pantalla_ajustes.dart';
import 'pantalla_analisis.dart';
import 'pantalla_datos.dart';
import 'pantalla_graficas.dart';
import 'pantalla_inicio.dart';
import 'pantalla_probabilidad.dart';
import 'pantalla_resultados.dart';
import 'pantalla_variables.dart';

const _anchoMinimoEscritorio = 900.0;
const _anchoPanelAsistente = 400.0;

class EstructuraPrincipal extends StatefulWidget {
  const EstructuraPrincipal({super.key});

  @override
  State<EstructuraPrincipal> createState() => _EstructuraPrincipalState();
}

class _EstructuraPrincipalState extends State<EstructuraPrincipal> {
  // Para mostrar el tutorial solo cuando se cambia de pantalla.
  Pagina? _ultimaPagina;
  bool _arranqueTerminado = false;

  @override
  void initState() {
    super.initState();
    _alAbrirLaApp();
  }

  /// Al abrir la app: 1) pedir la clave de Gemini si falta,
  /// 2) mostrar el tutorial de bienvenida si es la primera vez.
  Future<void> _alAbrirLaApp() async {
    final asistente = context.read<EstadoAsistente>();
    final guia = context.read<EstadoGuia>();
    await asistente.cargarAjustes();
    await guia.cargar();

    if (!asistente.tieneClave && mounted) {
      await mostrarDialogoClaveApi(context);
    }

    _arranqueTerminado = true;
    if (mounted) {
      _mostrarTutorialSiEsNueva(context.read<EstadoNavegacion>().paginaActual);
    }
  }

  /// Si el usuario nunca vio el tutorial de esta pantalla, se lo mostramos.
  void _mostrarTutorialSiEsNueva(Pagina pagina) {
    _ultimaPagina = pagina;
    if (context.read<EstadoGuia>().yaVio(pagina)) {
      return;
    }
    mostrarTutorial(context, pagina);
  }

  /// Se llama en cada dibujo; solo actúa cuando la pantalla cambió.
  void _revisarCambioDePantalla(Pagina pagina) {
    if (!_arranqueTerminado || pagina == _ultimaPagina) {
      return;
    }
    // Esperamos a que la pantalla nueva termine de dibujarse.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _mostrarTutorialSiEsNueva(pagina);
      }
    });
    _ultimaPagina = pagina;
  }

  @override
  Widget build(BuildContext context) {
    final navegacion = context.watch<EstadoNavegacion>();
    _revisarCambioDePantalla(navegacion.paginaActual);
    final esEscritorio = MediaQuery.sizeOf(context).width >= _anchoMinimoEscritorio;

    final pantalla = Scaffold(
      drawer: esEscritorio ? null : const Drawer(child: BarraLateral(cerrarAlElegir: true)),
      body: Stack(
        children: [
          Row(
            children: [
              if (esEscritorio) const BarraLateral(),
              Expanded(
                child: Column(
                  children: [
                    BarraSuperior(mostrarBotonMenu: !esEscritorio),
                    Expanded(
                      child: FondoCuadriculado(
                        child: _CambioDePantalla(
                          pagina: navegacion.paginaActual,
                          child: _pantallaActual(navegacion.paginaActual),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // En PC el panel se abre como una columna más a la derecha:
              // crece de 0 a 400 px, así se ve de dónde sale.
              if (esEscritorio)
                AnimatedContainer(
                  duration: sinMovimiento(context) ? Duration.zero : Duraciones.media,
                  curve: Curves.easeOutCubic,
                  width: navegacion.asistenteAbierto ? _anchoPanelAsistente : 0,
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    border: navegacion.asistenteAbierto
                        ? const Border(left: BorderSide(color: ColoresUcal.borde))
                        : null,
                  ),
                  // El panel siempre mide 400; mientras el espacio crece, se va descubriendo.
                  child: navegacion.asistenteAbierto
                      ? const OverflowBox(
                          alignment: Alignment.centerLeft,
                          minWidth: _anchoPanelAsistente,
                          maxWidth: _anchoPanelAsistente,
                          child: PanelAsistente(),
                        )
                      : null,
                ),
            ],
          ),
          // En celular el panel cubre toda la pantalla.
          if (!esEscritorio && navegacion.asistenteAbierto)
            const Positioned.fill(child: Aparecer(child: PanelAsistente())),
          // El globo se esconde mientras el panel está abierto, y vuelve
          // con un pequeño rebote al cerrarlo.
          if (!navegacion.asistenteAbierto)
            const Positioned(right: 24, bottom: 24, child: _Rebote(child: GloboAsistente())),
        ],
      ),
    );

    // Atajos de teclado en PC: Ctrl+S guarda, Ctrl+O abre.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): () => guardarProyecto(context),
        const SingleActivator(LogicalKeyboardKey.keyO, control: true): () => abrirProyecto(context),
      },
      child: Focus(autofocus: true, child: pantalla),
    );
  }

  Widget _pantallaActual(Pagina pagina) {
    switch (pagina) {
      case Pagina.inicio:
        return const PantallaInicio();
      case Pagina.datos:
        return const PantallaDatos();
      case Pagina.variables:
        return const PantallaVariables();
      case Pagina.analisis:
        return const PantallaAnalisis();
      case Pagina.graficas:
        return const PantallaGraficas();
      case Pagina.probabilidad:
        return const PantallaProbabilidad();
      case Pagina.resultados:
        return const PantallaResultados();
      case Pagina.ajustes:
        return const PantallaAjustes();
    }
  }
}

/// Al cambiar de pantalla, la nueva aparece con un fundido corto y sube
/// unos pocos píxeles: así se nota qué cambió. Si el sistema pide reducir
/// animaciones, el cambio es instantáneo.
class _CambioDePantalla extends StatelessWidget {
  final Pagina pagina;
  final Widget child;

  const _CambioDePantalla({required this.pagina, required this.child});

  @override
  Widget build(BuildContext context) {
    final sinAnimaciones = MediaQuery.of(context).disableAnimations;

    return AnimatedSwitcher(
      duration: sinAnimaciones ? Duration.zero : const Duration(milliseconds: 240),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (hijo, animacion) {
        final desplazamiento = Tween(begin: const Offset(0, 0.015), end: Offset.zero).animate(animacion);
        return FadeTransition(
          opacity: animacion,
          child: SlideTransition(position: desplazamiento, child: hijo),
        );
      },
      // La clave hace que AnimatedSwitcher sepa que es otra pantalla.
      child: KeyedSubtree(key: ValueKey(pagina), child: child),
    );
  }
}

/// Crece desde 60 % con un rebote al aparecer (para el globo de Gemini).
class _Rebote extends StatelessWidget {
  final Widget child;

  const _Rebote({required this.child});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return child;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.6, end: 1),
      duration: Duraciones.media,
      curve: Curves.elasticOut,
      child: child,
      builder: (context, escala, hijo) => Transform.scale(scale: escala, child: hijo),
    );
  }
}
