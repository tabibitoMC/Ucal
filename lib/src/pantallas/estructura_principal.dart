// Estructura de la app: barra lateral + barra superior + pantalla actual
// + panel del asistente + globo flotante.
//
// En PC (pantalla ancha) la barra lateral está fija y el panel de Gemini se
// abre a la derecha. En celular la barra lateral es un menú deslizable y el
// panel de Gemini ocupa toda la pantalla.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/asistente/dialogo_clave_api.dart';
import '../componentes/asistente/globo_asistente.dart';
import '../componentes/asistente/panel_asistente.dart';
import '../componentes/layout/barra_lateral.dart';
import '../componentes/layout/barra_superior.dart';
import '../estado/estado_asistente.dart';
import '../estado/estado_navegacion.dart';
import '../tema/colores.dart';
import 'pantalla_ajustes.dart';
import 'pantalla_analisis.dart';
import 'pantalla_datos.dart';
import 'pantalla_graficas.dart';
import 'pantalla_inicio.dart';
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
  @override
  void initState() {
    super.initState();
    _pedirClaveSiFalta();
  }

  /// Al abrir la app, si no hay clave de Gemini guardada, la pedimos.
  Future<void> _pedirClaveSiFalta() async {
    final asistente = context.read<EstadoAsistente>();
    await asistente.cargarAjustes();

    if (!asistente.tieneClave && mounted) {
      await mostrarDialogoClaveApi(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final navegacion = context.watch<EstadoNavegacion>();
    final esEscritorio = MediaQuery.sizeOf(context).width >= _anchoMinimoEscritorio;

    return Scaffold(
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
                    Expanded(child: _pantallaActual(navegacion.paginaActual)),
                  ],
                ),
              ),
              // En PC el panel se abre como una columna más a la derecha.
              if (esEscritorio && navegacion.asistenteAbierto)
                Container(
                  width: _anchoPanelAsistente,
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: ColoresUcal.borde)),
                  ),
                  child: const PanelAsistente(),
                ),
            ],
          ),
          // En celular el panel cubre toda la pantalla.
          if (!esEscritorio && navegacion.asistenteAbierto)
            const Positioned.fill(child: PanelAsistente()),
          // El globo se esconde mientras el panel está abierto.
          if (!navegacion.asistenteAbierto)
            const Positioned(right: 24, bottom: 24, child: GloboAsistente()),
        ],
      ),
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
      case Pagina.resultados:
        return const PantallaResultados();
      case Pagina.ajustes:
        return const PantallaAjustes();
    }
  }
}
