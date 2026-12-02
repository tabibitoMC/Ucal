// Panel del asistente: encabezado, selector de los 4 modos y el contenido
// del modo elegido.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_asistente.dart';
import '../../estado/estado_navegacion.dart';
import '../../tema/colores.dart';
import 'avatar_gemini.dart';
import 'sin_clave.dart';
import 'vista_autollenado.dart';
import 'vista_chat.dart';
import 'vista_consejos.dart';
import 'vista_revision.dart';

class PanelAsistente extends StatelessWidget {
  const PanelAsistente({super.key});

  @override
  Widget build(BuildContext context) {
    final asistente = context.watch<EstadoAsistente>();

    return Material(
      color: ColoresUcal.tarjeta,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Encabezado(),
            if (asistente.tieneClave) ...[
              const _SelectorDeModo(),
              const Divider(height: 1),
              if (asistente.error != null) _MensajeError(texto: asistente.error!),
              Expanded(child: _contenidoDelModo(asistente.modo)),
            ] else
              const Expanded(child: SinClave()),
          ],
        ),
      ),
    );
  }

  Widget _contenidoDelModo(ModoAsistente modo) {
    switch (modo) {
      case ModoAsistente.chat:
        return const VistaChat();
      case ModoAsistente.autollenado:
        return const VistaAutollenado();
      case ModoAsistente.consejos:
        return const VistaConsejos();
      case ModoAsistente.revision:
        return const VistaRevision();
    }
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    final ocupado = context.select<EstadoAsistente, bool>((estado) => estado.ocupado);

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(gradient: ColoresUcal.degradadoGemini),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: AvatarGemini(tamano: 38, pensando: ocupado),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Gemi, tu asistente Gemini',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                ),
                // El texto cambia con un fundido cuando Gemini empieza o termina.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Text(
                    ocupado ? 'Pensando…' : 'Listo para ayudarte',
                    key: ValueKey(ocupado),
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => context.read<EstadoNavegacion>().cerrarAsistente(),
          ),
        ],
      ),
    );
  }
}

class _SelectorDeModo extends StatelessWidget {
  const _SelectorDeModo();

  @override
  Widget build(BuildContext context) {
    final asistente = context.watch<EstadoAsistente>();

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _BotonModo(ModoAsistente.chat, 'Chat', Icons.chat_bubble_outline, asistente),
          _BotonModo(ModoAsistente.autollenado, 'Autollenar', Icons.edit_note, asistente),
          _BotonModo(ModoAsistente.consejos, 'Consejos', Icons.tips_and_updates_outlined, asistente),
          _BotonModo(ModoAsistente.revision, 'Revisión', Icons.fact_check_outlined, asistente),
        ],
      ),
    );
  }
}

class _BotonModo extends StatelessWidget {
  final ModoAsistente modo;
  final String texto;
  final IconData icono;
  final EstadoAsistente asistente;

  const _BotonModo(this.modo, this.texto, this.icono, this.asistente);

  @override
  Widget build(BuildContext context) {
    final seleccionado = asistente.modo == modo;
    final color = seleccionado ? ColoresUcal.geminiAzul : ColoresUcal.textoSuave;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        // No dejamos cambiar de modo mientras Gemini trabaja.
        onTap: asistente.ocupado ? null : () => asistente.cambiarModo(modo),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: seleccionado ? ColoresUcal.geminiAzul.withValues(alpha: 0.1) : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Icon(icono, color: color, size: 20),
              const SizedBox(height: 3),
              Text(
                texto,
                style: TextStyle(
                  fontSize: 11.5,
                  color: color,
                  fontWeight: seleccionado ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MensajeError extends StatelessWidget {
  final String texto;
  const _MensajeError({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ColoresUcal.coral.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: ColoresUcal.coral, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(texto, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
