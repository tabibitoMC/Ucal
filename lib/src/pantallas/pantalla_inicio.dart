// Pantalla de inicio tipo dashboard: indicadores, acciones rápidas,
// una vista rápida de los datos y los últimos resultados.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/comunes/tarjeta.dart';
import '../componentes/comunes/tarjeta_indicador.dart';
import '../componentes/graficas/histograma.dart';
import '../componentes/guia/descripcion_pantalla.dart';
import '../estado/estado_asistente.dart';
import '../estado/estado_guia.dart';
import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';
import '../tema/colores.dart';

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    final proyecto = context.watch<EstadoProyecto>();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const DescripcionPantalla(pagina: Pagina.inicio),
        const SizedBox(height: 20),
        _FilaDeIndicadores(proyecto: proyecto),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, limites) {
            // En pantallas anchas, dos columnas; en celular, una sola.
            if (limites.maxWidth > 900) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(flex: 2, child: _PrimerosPasos()),
                  const SizedBox(width: 20),
                  Expanded(flex: 3, child: _VistaRapida(datos: proyecto.datos)),
                ],
              );
            }
            return Column(
              children: [
                const _PrimerosPasos(),
                const SizedBox(height: 20),
                _VistaRapida(datos: proyecto.datos),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        _UltimosResultados(resultados: proyecto.resultados),
      ],
    );
  }
}

class _FilaDeIndicadores extends StatelessWidget {
  final EstadoProyecto proyecto;
  const _FilaDeIndicadores({required this.proyecto});

  @override
  Widget build(BuildContext context) {
    final datos = proyecto.datos;
    final totalCeldas = datos.cantidadDeFilas * datos.cantidadDeVariables;
    final vacias = datos.contarCeldasVacias();
    final porcentajeCompleto = totalCeldas == 0 ? 0 : (totalCeldas - vacias) / totalCeldas * 100;

    final indicadores = [
      TarjetaIndicador(
        titulo: 'Casos',
        valor: '${datos.cantidadDeFilas}',
        detalle: 'filas',
        icono: Icons.people_outline,
        color: ColoresUcal.primario,
      ),
      TarjetaIndicador(
        titulo: 'Variables',
        valor: '${datos.cantidadDeVariables}',
        detalle: 'columnas',
        icono: Icons.view_column_outlined,
        color: ColoresUcal.azul,
      ),
      TarjetaIndicador(
        titulo: 'Completos',
        valor: '${porcentajeCompleto.toStringAsFixed(0)} %',
        detalle: '$vacias vacías',
        icono: Icons.donut_large,
        color: ColoresUcal.verde,
      ),
      TarjetaIndicador(
        titulo: 'Análisis',
        valor: '${proyecto.resultados.length}',
        detalle: 'resultados',
        icono: Icons.insert_chart_outlined,
        color: ColoresUcal.violeta,
      ),
    ];

    // Se acomodan solos: 4 por fila en PC y 2 en celular.
    return LayoutBuilder(
      builder: (context, limites) {
        var porFila = 4;
        if (limites.maxWidth < 1000) {
          porFila = 2;
        }
        final ancho = (limites.maxWidth - (porFila - 1) * 16) / porFila;

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final indicador in indicadores) SizedBox(width: ancho, child: indicador),
          ],
        );
      },
    );
  }
}

/// Lista guiada con los 4 pasos para usar Ucal. Marca con ✓ los que ya
/// hiciste y resalta el que toca ahora, para que siempre sepas qué sigue.
class _PrimerosPasos extends StatelessWidget {
  const _PrimerosPasos();

  @override
  Widget build(BuildContext context) {
    final proyecto = context.watch<EstadoProyecto>();
    final guia = context.watch<EstadoGuia>();
    final navegacion = context.read<EstadoNavegacion>();

    final hayDatos = !proyecto.datos.estaVacio;
    final revisoVariables = hayDatos && guia.yaVio(Pagina.variables);
    final hayResultados = proyecto.resultados.isNotEmpty;
    final vioResultados = hayResultados && guia.yaVio(Pagina.resultados);

    // El paso actual es el primero que falta.
    final hechos = [hayDatos, revisoVariables, hayResultados, vioResultados];
    final pasoActual = hechos.indexOf(false);

    return Tarjeta(
      titulo: 'Primeros pasos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Paso(
            numero: 1,
            titulo: 'Pon tus datos en la tabla',
            texto: 'Importa un Excel/CSV, deja que Gemini lo llene o escríbelos a mano.',
            hecho: hechos[0],
            esElActual: pasoActual == 0,
            boton: TextButton(
              onPressed: () => navegacion.irA(Pagina.datos),
              child: const Text('Ir a la tabla'),
            ),
          ),
          _Paso(
            numero: 2,
            titulo: 'Revisa tus variables',
            texto: 'Dile a Ucal qué es cada columna (ej: 1 = Hombre, 2 = Mujer).',
            hecho: hechos[1],
            esElActual: pasoActual == 1,
            boton: TextButton(
              onPressed: () => navegacion.irA(Pagina.variables),
              child: const Text('Ver variables'),
            ),
          ),
          _Paso(
            numero: 3,
            titulo: 'Calcula o grafica',
            texto: 'Elige un análisis (promedios, prueba t…) o una gráfica.',
            hecho: hechos[2],
            esElActual: pasoActual == 2,
            boton: Wrap(
              children: [
                TextButton(
                  onPressed: () => navegacion.irA(Pagina.analisis),
                  child: const Text('Estadísticas'),
                ),
                TextButton(
                  onPressed: () => navegacion.irA(Pagina.graficas),
                  child: const Text('Gráficas'),
                ),
              ],
            ),
          ),
          _Paso(
            numero: 4,
            titulo: 'Lee tus resultados',
            texto: 'Tablas, gráfica, interpretación y la solución paso a paso.',
            hecho: hechos[3],
            esElActual: pasoActual == 3,
            esElUltimo: true,
            boton: TextButton(
              onPressed: () => navegacion.irA(Pagina.resultados),
              child: const Text('Ver resultados'),
            ),
          ),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: ColoresUcal.geminiAzul),
            icon: const Icon(Icons.auto_awesome, size: 18),
            label: const Text('¿Dudas? Pregúntale a Gemini'),
            onPressed: () {
              context.read<EstadoAsistente>().cambiarModo(ModoAsistente.chat);
              navegacion.abrirAsistente();
            },
          ),
        ],
      ),
    );
  }
}

class _Paso extends StatelessWidget {
  final int numero;
  final String titulo;
  final String texto;
  final bool hecho;
  final bool esElActual;
  final bool esElUltimo;
  final Widget boton;

  const _Paso({
    required this.numero,
    required this.titulo,
    required this.texto,
    required this.hecho,
    required this.esElActual,
    required this.boton,
    this.esElUltimo = false,
  });

  @override
  Widget build(BuildContext context) {
    // Verde si está hecho, cian si es el que toca, gris si falta.
    var color = ColoresUcal.borde;
    if (hecho) {
      color = ColoresUcal.verde;
    } else if (esElActual) {
      color = ColoresUcal.primario;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Círculo con el número (o ✓) y la línea que une los pasos.
          Column(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: hecho || esElActual ? color : ColoresUcal.fondo,
                child: hecho
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : Text(
                        '$numero',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: esElActual ? Colors.white : ColoresUcal.textoSuave,
                        ),
                      ),
              ),
              if (!esElUltimo)
                Expanded(child: Container(width: 2, color: hecho ? ColoresUcal.verde : ColoresUcal.borde)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Wrap: si no entra en una línea, la etiqueta "AHORA" baja.
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
                      if (esElActual)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: ColoresUcal.primarioSuave,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'AHORA',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: ColoresUcal.primarioOscuro),
                          ),
                        ),
                    ],
                  ),
                  Text(texto, style: const TextStyle(fontSize: 12.5, color: ColoresUcal.textoSuave)),
                  Align(alignment: Alignment.centerLeft, child: boton),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Muestra el histograma de la primera variable numérica de escala.
class _VistaRapida extends StatelessWidget {
  final Dataset datos;
  const _VistaRapida({required this.datos});

  @override
  Widget build(BuildContext context) {
    final columna = _primeraVariableDeEscala();

    if (columna == -1) {
      return const Tarjeta(
        titulo: 'Vista rápida',
        child: SizedBox(
          height: 240,
          child: Center(
            child: Text(
              'Cuando cargues datos numéricos, aquí verás su distribución.',
              style: TextStyle(color: ColoresUcal.textoSuave),
            ),
          ),
        ),
      );
    }

    final variable = datos.variables[columna];
    return Tarjeta(
      titulo: 'Vista rápida · ${variable.nombreVisible}',
      child: SizedBox(
        height: 240,
        child: Histograma(valores: datos.columnaComoNumeros(columna)),
      ),
    );
  }

  int _primeraVariableDeEscala() {
    for (var i = 0; i < datos.cantidadDeVariables; i++) {
      final variable = datos.variables[i];
      final esEscala = variable.nivel == NivelMedida.escala;
      final esNumerica = variable.tipo == TipoVariable.numerica;

      if (esEscala && esNumerica && datos.columnaComoNumeros(i).length > 1) {
        return i;
      }
    }
    return -1;
  }
}

class _UltimosResultados extends StatelessWidget {
  final List<Resultado> resultados;
  const _UltimosResultados({required this.resultados});

  @override
  Widget build(BuildContext context) {
    return Tarjeta(
      titulo: 'Últimos resultados',
      accion: TextButton(
        onPressed: () => context.read<EstadoNavegacion>().irA(Pagina.resultados),
        child: const Text('Ver todos'),
      ),
      child: resultados.isEmpty
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Todavía no hay análisis.', style: TextStyle(color: ColoresUcal.textoSuave)),
            )
          : Column(
              children: [
                for (final resultado in resultados.take(5))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.insert_chart_outlined, color: ColoresUcal.primario),
                    title: Text(resultado.titulo),
                    subtitle: Text(
                      resultado.interpretacion,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => context.read<EstadoNavegacion>().irA(Pagina.resultados),
                  ),
              ],
            ),
    );
  }
}
