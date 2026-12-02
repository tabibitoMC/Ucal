// Tarjeta con un resultado completo: tablas, gráfica, interpretación,
// advertencias y la solución paso a paso (desplegable).

import 'package:backend/backend.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_asistente.dart';
import '../../estado/estado_navegacion.dart';
import '../../estado/estado_proyecto.dart';
import '../../tema/colores.dart';
import '../comunes/aparecer.dart';
import '../comunes/tarjeta.dart';
import '../graficas/grafica_resultado.dart';
import 'pasos_solucion.dart';
import 'tabla_resultado.dart';

class TarjetaResultado extends StatelessWidget {
  final Resultado resultado;

  const TarjetaResultado({super.key, required this.resultado});

  /// Recién calculado (hace menos de 3 s): entra con animación.
  bool get _esNuevo => DateTime.now().difference(resultado.fecha) < const Duration(seconds: 3);

  @override
  Widget build(BuildContext context) {
    return Aparecer(activo: _esNuevo, child: _tarjeta(context));
  }

  Widget _tarjeta(BuildContext context) {
    return Tarjeta(
      titulo: resultado.titulo,
      accion: _Botones(resultado: resultado),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final advertencia in resultado.advertencias) _Aviso(texto: advertencia),

          for (final tabla in resultado.tablas)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: VistaTablaResultado(tabla: tabla),
            ),

          if (resultado.grafica != null) ...[
            Text(resultado.grafica!.titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            RevelarDeIzquierda(activo: _esNuevo, child: GraficaResultado(datos: resultado.grafica!)),
            const SizedBox(height: 18),
          ],

          if (resultado.interpretacion.isNotEmpty) _Interpretacion(texto: resultado.interpretacion),

          if (resultado.pasos.isNotEmpty)
            Theme(
              // Quitamos las líneas que el ExpansionTile pone por defecto.
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                leading: const Icon(Icons.school_outlined, color: ColoresUcal.primario),
                title: const Text(
                  'Ver solución paso a paso',
                  style: TextStyle(fontWeight: FontWeight.w600, color: ColoresUcal.primarioOscuro),
                ),
                children: [PasosSolucion(pasos: resultado.pasos)],
              ),
            ),
        ],
      ),
    );
  }
}

class _Botones extends StatelessWidget {
  final Resultado resultado;
  const _Botones({required this.resultado});

  @override
  Widget build(BuildContext context) {
    // En celular el botón de Gemini queda solo con su ícono, para que el
    // título del resultado tenga espacio.
    final esAngosta = MediaQuery.sizeOf(context).width < 600;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Copiar tablas (para pegar en Excel o Word)',
          icon: const Icon(Icons.copy_outlined, size: 20, color: ColoresUcal.textoSuave),
          onPressed: () => _copiar(context),
        ),
        if (esAngosta)
          IconButton(
            tooltip: 'Revisar con Gemini',
            icon: const Icon(Icons.fact_check_outlined, size: 20, color: ColoresUcal.primario),
            onPressed: () => _revisarConGemini(context),
          )
        else
          TextButton.icon(
            icon: const Icon(Icons.fact_check_outlined, size: 18),
            label: const Text('Revisar con Gemini'),
            onPressed: () => _revisarConGemini(context),
          ),
        IconButton(
          tooltip: 'Quitar',
          icon: const Icon(Icons.close, size: 20, color: ColoresUcal.textoSuave),
          onPressed: () => context.read<EstadoProyecto>().eliminarResultado(resultado),
        ),
      ],
    );
  }

  /// Copia las tablas separadas por tabulaciones: al pegar en Excel o Word
  /// cada número cae en su propia celda.
  Future<void> _copiar(BuildContext context) async {
    final mensajero = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: resultadoComoTextoParaPegar(resultado)));
    mensajero.showSnackBar(
      const SnackBar(content: Text('Tablas copiadas. Pégalas en Excel o Word con Ctrl+V.')),
    );
  }

  void _revisarConGemini(BuildContext context) {
    final asistente = context.read<EstadoAsistente>();
    final proyecto = context.read<EstadoProyecto>();

    asistente.cambiarModo(ModoAsistente.revision);
    context.read<EstadoNavegacion>().abrirAsistente();
    asistente.revisar(proyecto, resultado);
  }
}

class _Aviso extends StatelessWidget {
  final String texto;
  const _Aviso({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColoresUcal.ambar.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ColoresUcal.ambar.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, color: ColoresUcal.ambar, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(texto, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}

class _Interpretacion extends StatelessWidget {
  final String texto;
  const _Interpretacion({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ColoresUcal.primarioSuave,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline, color: ColoresUcal.primarioOscuro, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(texto, style: const TextStyle(height: 1.4))),
        ],
      ),
    );
  }
}
