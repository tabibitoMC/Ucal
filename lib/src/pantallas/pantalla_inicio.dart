// Pantalla de inicio tipo dashboard: indicadores, acciones rápidas,
// una vista rápida de los datos y los últimos resultados.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/comunes/tarjeta.dart';
import '../componentes/comunes/tarjeta_indicador.dart';
import '../componentes/graficas/histograma.dart';
import '../estado/estado_asistente.dart';
import '../estado/estado_navegacion.dart';
import '../estado/estado_proyecto.dart';
import '../servicios/importar_con_mensajes.dart';
import '../tema/colores.dart';

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    final proyecto = context.watch<EstadoProyecto>();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _FilaDeIndicadores(proyecto: proyecto),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, limites) {
            // En pantallas anchas, dos columnas; en celular, una sola.
            if (limites.maxWidth > 900) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _VistaRapida(datos: proyecto.datos)),
                  const SizedBox(width: 20),
                  const Expanded(flex: 2, child: _AccionesRapidas()),
                ],
              );
            }
            return Column(
              children: [
                const _AccionesRapidas(),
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

class _AccionesRapidas extends StatelessWidget {
  const _AccionesRapidas();

  @override
  Widget build(BuildContext context) {
    return Tarjeta(
      titulo: 'Empezar',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BotonAccion(
            icono: Icons.upload_file,
            titulo: 'Importar Excel o CSV',
            subtitulo: 'Carga directa de un archivo ordenado',
            color: ColoresUcal.primario,
            alTocar: () => importarArchivoConMensajes(context),
          ),
          _BotonAccion(
            icono: Icons.auto_awesome,
            titulo: 'Autollenar con Gemini',
            subtitulo: 'Para archivos desordenados, PDF o fotos',
            color: ColoresUcal.geminiAzul,
            alTocar: () => _abrirAutollenado(context),
          ),
          _BotonAccion(
            icono: Icons.functions,
            titulo: 'Nuevo análisis',
            subtitulo: 'Descriptivos, frecuencias, prueba t…',
            color: ColoresUcal.violeta,
            alTocar: () => context.read<EstadoNavegacion>().irA(Pagina.analisis),
          ),
        ],
      ),
    );
  }

  void _abrirAutollenado(BuildContext context) {
    context.read<EstadoAsistente>().cambiarModo(ModoAsistente.autollenado);
    context.read<EstadoNavegacion>().abrirAsistente();
  }
}

class _BotonAccion extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String subtitulo;
  final Color color;
  final VoidCallback alTocar;

  const _BotonAccion({
    required this.icono,
    required this.titulo,
    required this.subtitulo,
    required this.color,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: alTocar,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: ColoresUcal.borde),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icono, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(subtitulo, style: const TextStyle(fontSize: 12, color: ColoresUcal.textoSuave)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: ColoresUcal.textoSuave),
            ],
          ),
        ),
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
