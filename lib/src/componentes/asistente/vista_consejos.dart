// Modo Consejos: Gemini revisa la tabla y lo que el usuario piensa hacer.
// Los consejos que apuntan a una celda la pintan de color en la tabla.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_asistente.dart';
import '../../estado/estado_navegacion.dart';
import '../../estado/estado_proyecto.dart';
import '../../tema/colores.dart';

class VistaConsejos extends StatefulWidget {
  const VistaConsejos({super.key});

  @override
  State<VistaConsejos> createState() => _VistaConsejosState();
}

class _VistaConsejosState extends State<VistaConsejos> {
  final _queHara = TextEditingController();

  @override
  void dispose() {
    _queHara.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asistente = context.watch<EstadoAsistente>();
    final hayDatos = !context.watch<EstadoProyecto>().datos.estaVacio;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Reviso tus datos antes de que analices: errores de tipeo, valores raros, '
          'variables mal configuradas y si el análisis o la gráfica que piensas usar es el adecuado.',
          style: TextStyle(color: ColoresUcal.textoSuave, height: 1.45),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _queHara,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: '¿Qué piensas hacer? (ej: "comparar notas entre turnos con una prueba t")',
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: ColoresUcal.geminiAzul),
          icon: asistente.ocupado
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.tips_and_updates_outlined),
          label: Text(asistente.ocupado ? 'Revisando…' : 'Revisar mis datos'),
          onPressed: (asistente.ocupado || !hayDatos) ? null : _revisar,
        ),
        if (!hayDatos)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Primero carga o escribe datos.', style: TextStyle(color: ColoresUcal.textoSuave)),
          ),
        if (asistente.consejos != null) ..._construirConsejos(context, asistente.consejos!),
      ],
    );
  }

  List<Widget> _construirConsejos(BuildContext context, RespuestaConsejos respuesta) {
    return [
      const SizedBox(height: 18),
      Text(respuesta.resumen, style: const TextStyle(fontWeight: FontWeight.w600, height: 1.4)),
      const SizedBox(height: 10),
      for (final consejo in respuesta.consejos) _TarjetaConsejo(consejo: consejo),
      if (respuesta.consejos.any((consejo) => consejo.apuntaACelda))
        TextButton.icon(
          icon: const Icon(Icons.grid_on_outlined),
          label: const Text('Ver celdas marcadas en la tabla'),
          onPressed: () => context.read<EstadoNavegacion>().irA(Pagina.datos),
        ),
    ];
  }

  void _revisar() {
    final proyecto = context.read<EstadoProyecto>();
    context.read<EstadoAsistente>().pedirConsejosDeDatos(proyecto, _queHara.text);
  }
}

class _TarjetaConsejo extends StatelessWidget {
  final Consejo consejo;
  const _TarjetaConsejo({required this.consejo});

  @override
  Widget build(BuildContext context) {
    final color = _colorDelTipo(consejo.tipo);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border(left: BorderSide(color: color, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (consejo.apuntaACelda)
            Text(
              'Fila ${consejo.fila! + 1} · ${consejo.variable}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
            ),
          Text(consejo.mensaje, style: const TextStyle(fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }

  Color _colorDelTipo(TipoConsejo tipo) {
    switch (tipo) {
      case TipoConsejo.error:
        return ColoresUcal.coral;
      case TipoConsejo.aviso:
        return ColoresUcal.ambar;
      case TipoConsejo.idea:
        return ColoresUcal.azul;
    }
  }
}
