// Modo Revisión: Gemini audita un resultado ya calculado.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_asistente.dart';
import '../../estado/estado_proyecto.dart';
import '../../tema/colores.dart';

class VistaRevision extends StatelessWidget {
  const VistaRevision({super.key});

  @override
  Widget build(BuildContext context) {
    final asistente = context.watch<EstadoAsistente>();
    final proyecto = context.watch<EstadoProyecto>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Reviso un análisis que ya hiciste: si era la prueba correcta, si se cumplen '
          'los supuestos y si la interpretación está bien o le falta algo.',
          style: TextStyle(color: ColoresUcal.textoSuave, height: 1.45),
        ),
        const SizedBox(height: 14),
        if (proyecto.resultados.isEmpty)
          const Text(
            'Todavía no hay resultados. Ve a "Estadísticas" o "Gráficas" y crea uno.',
            style: TextStyle(color: ColoresUcal.textoSuave),
          )
        else
          for (final resultado in proyecto.resultados.take(6))
            _BotonResultado(resultado: resultado),
        if (asistente.ocupado)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (!asistente.ocupado && asistente.revision != null)
          _VistaVeredicto(
            revision: asistente.revision!,
            titulo: asistente.resultadoRevisado?.titulo ?? '',
          ),
      ],
    );
  }
}

class _BotonResultado extends StatelessWidget {
  final Resultado resultado;
  const _BotonResultado({required this.resultado});

  @override
  Widget build(BuildContext context) {
    final asistente = context.watch<EstadoAsistente>();
    final esElRevisado = asistente.resultadoRevisado == resultado;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          side: BorderSide(color: esElRevisado ? ColoresUcal.geminiAzul : ColoresUcal.borde),
        ),
        icon: const Icon(Icons.insert_chart_outlined, size: 18),
        label: Text(resultado.titulo, overflow: TextOverflow.ellipsis),
        onPressed: asistente.ocupado
            ? null
            : () => asistente.revisar(context.read<EstadoProyecto>(), resultado),
      ),
    );
  }
}

class _VistaVeredicto extends StatelessWidget {
  final Revision revision;
  final String titulo;

  const _VistaVeredicto({required this.revision, required this.titulo});

  @override
  Widget build(BuildContext context) {
    final (texto, color, icono) = _estiloDelVeredicto(revision.veredicto);

    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, color: color),
              const SizedBox(width: 8),
              Text(texto, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 4),
          Text(titulo, style: const TextStyle(fontSize: 12, color: ColoresUcal.textoSuave)),
          const SizedBox(height: 10),
          Text(revision.resumen, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 10),
          for (final observacion in revision.observaciones)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(child: Text(observacion, style: const TextStyle(fontSize: 13, height: 1.4))),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Devuelve (texto, color, ícono) según el veredicto.
  (String, Color, IconData) _estiloDelVeredicto(Veredicto veredicto) {
    switch (veredicto) {
      case Veredicto.correcto:
        return ('Correcto', ColoresUcal.verde, Icons.check_circle_outline);
      case Veredicto.mejorable:
        return ('Se puede mejorar', ColoresUcal.ambar, Icons.tune);
      case Veredicto.faltaAlgo:
        return ('Falta algo', ColoresUcal.coral, Icons.error_outline);
    }
  }
}
