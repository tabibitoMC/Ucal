// Modo Autollenado: el usuario elige un archivo y Gemini llena la tabla
// como si fuera un cursor. Abajo se ve la bitácora de lo que va haciendo.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_asistente.dart';
import '../../estado/estado_navegacion.dart';
import '../../estado/estado_proyecto.dart';
import '../../servicios/archivos.dart';
import '../../servicios/confirmar.dart';
import '../../tema/colores.dart';

class VistaAutollenado extends StatefulWidget {
  const VistaAutollenado({super.key});

  @override
  State<VistaAutollenado> createState() => _VistaAutollenadoState();
}

class _VistaAutollenadoState extends State<VistaAutollenado> {
  final _indicaciones = TextEditingController();

  @override
  void dispose() {
    _indicaciones.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asistente = context.watch<EstadoAsistente>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Dame un Excel, CSV, PDF o foto con tus datos. Leo también las notas '
          'y el texto suelto del archivo, y lleno la tabla por ti.',
          style: TextStyle(color: ColoresUcal.textoSuave, height: 1.45),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _indicaciones,
          enabled: !asistente.ocupado,
          maxLines: 2,
          decoration: const InputDecoration(
            hintText: 'Indicaciones opcionales (ej: "solo la hoja 2", "ignora los retirados")',
          ),
        ),
        const SizedBox(height: 12),
        if (asistente.ocupado)
          OutlinedButton.icon(
            icon: const Icon(Icons.stop_circle_outlined, color: ColoresUcal.coral),
            label: const Text('Detener'),
            onPressed: asistente.detenerAutollenado,
          )
        else
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: ColoresUcal.geminiAzul),
            icon: const Icon(Icons.upload_file),
            label: const Text('Elegir archivo y empezar'),
            onPressed: _empezar,
          ),
        const SizedBox(height: 14),
        _SelectorVelocidad(asistente: asistente),
        if (asistente.bitacora.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Text('Lo que va haciendo Gemini', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          // Mostramos lo más nuevo arriba.
          for (final linea in asistente.bitacora.reversed.take(60))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(linea, style: const TextStyle(fontSize: 13, height: 1.35)),
            ),
        ],
      ],
    );
  }

  Future<void> _empezar() async {
    final asistente = context.read<EstadoAsistente>();
    final proyecto = context.read<EstadoProyecto>();
    final navegacion = context.read<EstadoNavegacion>();

    // Gemini arma la tabla desde cero: si ya hay datos, preguntamos antes.
    final seguir = await confirmarReemplazarDatos(context, 'Gemini va a crear la tabla desde cero con tu archivo.');
    if (!seguir) {
      return;
    }

    final archivo = await elegirArchivo(extensionesParaIA);
    if (archivo == null) {
      return;
    }

    // Llevamos al usuario a la tabla para que vea el cursor trabajando.
    navegacion.irA(Pagina.datos);
    await asistente.autollenar(archivo, proyecto, indicaciones: _indicaciones.text);
  }
}

class _SelectorVelocidad extends StatelessWidget {
  final EstadoAsistente asistente;
  const _SelectorVelocidad({required this.asistente});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.speed, size: 18, color: ColoresUcal.textoSuave),
        const SizedBox(width: 8),
        const Text('Velocidad:', style: TextStyle(color: ColoresUcal.textoSuave)),
        const SizedBox(width: 8),
        Expanded(
          child: SegmentedButton<VelocidadCursor>(
            showSelectedIcon: false,
            style: const ButtonStyle(visualDensity: VisualDensity.compact),
            segments: const [
              ButtonSegment(value: VelocidadCursor.normal, label: Text('Normal')),
              ButtonSegment(value: VelocidadCursor.rapida, label: Text('Rápida')),
              ButtonSegment(value: VelocidadCursor.instantanea, label: Text('Ya')),
            ],
            selected: {asistente.velocidad},
            onSelectionChanged: (seleccion) => asistente.cambiarVelocidad(seleccion.first),
          ),
        ),
      ],
    );
  }
}
