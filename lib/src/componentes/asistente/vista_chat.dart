// Modo Chat: conversación normal con Gemini.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_asistente.dart';
import '../../estado/estado_proyecto.dart';
import '../../tema/colores.dart';
import '../comunes/aparecer.dart';
import 'avatar_gemini.dart';

const _sugerencias = [
  '¿Qué prueba uso para comparar 3 grupos?',
  '¿Qué significa un p-valor de 0.03?',
  '¿Mis datos sirven para una correlación?',
];

class VistaChat extends StatefulWidget {
  const VistaChat({super.key});

  @override
  State<VistaChat> createState() => _VistaChatState();
}

class _VistaChatState extends State<VistaChat> {
  final _controlador = TextEditingController();

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asistente = context.watch<EstadoAsistente>();

    final mensajes = asistente.mensajes;
    final burbujas = <Widget>[
      for (var i = 0; i < mensajes.length; i++)
        // El último mensaje entra subiendo; la llave hace que los anteriores no se repitan.
        Aparecer(
          key: ValueKey(i),
          activo: i == mensajes.length - 1,
          child: _Burbuja(texto: mensajes[i].texto, esDelUsuario: mensajes[i].esDelUsuario),
        ),
      if (asistente.ocupado) const _Pensando(),
    ];

    return Column(
      children: [
        Expanded(
          child: burbujas.isEmpty
              ? _Bienvenida(alElegir: _enviar)
              : ListView(
                  padding: const EdgeInsets.all(14),
                  // reverse + lista al revés = lo más nuevo abajo y siempre visible.
                  reverse: true,
                  children: burbujas.reversed.toList(),
                ),
        ),
        _CajaDeTexto(
          controlador: _controlador,
          habilitada: !asistente.ocupado,
          alEnviar: () => _enviar(_controlador.text),
        ),
      ],
    );
  }

  void _enviar(String texto) {
    final proyecto = context.read<EstadoProyecto>();
    context.read<EstadoAsistente>().enviarChat(texto, proyecto);
    _controlador.clear();
  }
}

class _Bienvenida extends StatelessWidget {
  final ValueChanged<String> alElegir;
  const _Bienvenida({required this.alElegir});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Center(child: AvatarGemini(tamano: 84)),
        const SizedBox(height: 14),
        const Text(
          '¡Hola! Soy Gemi. Pregúntame lo que quieras sobre estadística o sobre tus datos. '
          'Yo no calculo: Ucal hace los cálculos exactos, yo te ayudo a entenderlos.',
          style: TextStyle(color: ColoresUcal.textoSuave, height: 1.45),
        ),
        const SizedBox(height: 16),
        for (final sugerencia in _sugerencias)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft),
              onPressed: () => alElegir(sugerencia),
              child: Text(sugerencia),
            ),
          ),
      ],
    );
  }
}

/// Mientras Gemini responde: Gemi pensando y la burbuja con "…".
class _Pensando extends StatelessWidget {
  const _Pensando();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          AvatarGemini(tamano: 34, pensando: true),
          SizedBox(width: 8),
          Text('Pensando…', style: TextStyle(color: ColoresUcal.textoSuave, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}

class _Burbuja extends StatelessWidget {
  final String texto;
  final bool esDelUsuario;

  const _Burbuja({required this.texto, required this.esDelUsuario});

  @override
  Widget build(BuildContext context) {
    final burbuja = _contenido();
    if (esDelUsuario) {
      return Align(alignment: Alignment.centerRight, child: burbuja);
    }
    // Los mensajes de Gemini llevan la carita de Gemi (quieta) al lado.
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(right: 6, top: 2),
          child: AvatarGemini(tamano: 26, animado: false),
        ),
        Flexible(child: burbuja),
      ],
    );
  }

  Widget _contenido() {
    return Align(
      alignment: esDelUsuario ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: esDelUsuario ? ColoresUcal.geminiAzul : ColoresUcal.fondo,
          borderRadius: BorderRadius.circular(14),
        ),
        child: SelectableText(
          texto,
          style: TextStyle(
            color: esDelUsuario ? Colors.white : ColoresUcal.texto,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _CajaDeTexto extends StatelessWidget {
  final TextEditingController controlador;
  final bool habilitada;
  final VoidCallback alEnviar;

  const _CajaDeTexto({
    required this.controlador,
    required this.habilitada,
    required this.alEnviar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: ColoresUcal.borde)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controlador,
              enabled: habilitada,
              decoration: const InputDecoration(hintText: 'Escribe tu pregunta…'),
              onSubmitted: (_) => alEnviar(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            style: IconButton.styleFrom(backgroundColor: ColoresUcal.geminiAzul),
            icon: const Icon(Icons.send_rounded, size: 20),
            onPressed: habilitada ? alEnviar : null,
          ),
        ],
      ),
    );
  }
}
