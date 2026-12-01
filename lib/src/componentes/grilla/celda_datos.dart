// Una celda de la tabla. Puede estar en 4 estados:
//   normal     -> muestra el texto
//   editando   -> muestra un campo de texto
//   cursor IA  -> Gemini está escribiendo aquí (borde azul + etiqueta "Gemini")
//   resaltada  -> un consejo de Gemini apunta a esta celda (fondo de color)

import 'package:backend/backend.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'cursor_parpadeante.dart';
import 'grilla_datos.dart';

class CeldaDatos extends StatelessWidget {
  final String texto;

  /// Ejemplo en gris dentro de la celda al editarla (ej: "escribe un número").
  final String pista;
  final bool editando;
  final bool cursorIA;
  final String textoIA;
  final Consejo? consejo;
  final VoidCallback alTocar;

  /// Enter: guarda y baja a la siguiente fila.
  final ValueChanged<String> alGuardar;

  /// Tocar fuera u otra celda: guarda lo escrito sin moverse.
  final ValueChanged<String> alGuardarSinMover;

  /// Escape o terminar la edición: cierra el campo.
  final VoidCallback alCancelar;

  const CeldaDatos({
    super.key,
    required this.texto,
    required this.pista,
    required this.editando,
    required this.cursorIA,
    required this.textoIA,
    required this.consejo,
    required this.alTocar,
    required this.alGuardar,
    required this.alGuardarSinMover,
    required this.alCancelar,
  });

  @override
  Widget build(BuildContext context) {
    if (editando) {
      return _CampoEdicion(
        textoInicial: texto,
        pista: pista,
        alGuardar: alGuardar,
        alGuardarSinMover: alGuardarSinMover,
        alCancelar: alCancelar,
      );
    }
    if (cursorIA) {
      return _CeldaConCursorIA(texto: textoIA);
    }

    Widget celda = GestureDetector(
      // "opaque": toda la celda responde al toque, aunque esté vacía.
      // Sin esto, solo respondía si tocabas encima de un texto.
      behavior: HitTestBehavior.opaque,
      onTap: alTocar,
      child: Container(
        width: anchoColumna,
        height: altoFila,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.centerLeft,
        color: _colorDeConsejo(),
        child: Text(texto, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
      ),
    );

    if (consejo != null) {
      celda = Tooltip(message: consejo!.mensaje, child: celda);
    }
    return celda;
  }

  Color? _colorDeConsejo() {
    if (consejo == null) {
      return null;
    }
    switch (consejo!.tipo) {
      case TipoConsejo.error:
        return ColoresUcal.coral.withValues(alpha: 0.18);
      case TipoConsejo.aviso:
        return ColoresUcal.ambar.withValues(alpha: 0.22);
      case TipoConsejo.idea:
        return ColoresUcal.azul.withValues(alpha: 0.14);
    }
  }
}

/// Campo de texto para editar una celda.
class _CampoEdicion extends StatefulWidget {
  final String textoInicial;
  final String pista;
  final ValueChanged<String> alGuardar;
  final ValueChanged<String> alGuardarSinMover;
  final VoidCallback alCancelar;

  const _CampoEdicion({
    required this.textoInicial,
    required this.pista,
    required this.alGuardar,
    required this.alGuardarSinMover,
    required this.alCancelar,
  });

  @override
  State<_CampoEdicion> createState() => _CampoEdicionState();
}

class _CampoEdicionState extends State<_CampoEdicion> {
  late final TextEditingController _controlador;
  final _foco = FocusNode();

  // true cuando ya se guardó con Enter o se canceló con Escape.
  bool _terminado = false;

  @override
  void initState() {
    super.initState();
    _controlador = TextEditingController(text: widget.textoInicial);
    _foco.requestFocus();

    // Si el usuario toca fuera (u otra celda), se cierra el campo.
    // Lo escrito NO se pierde: se guarda al cerrarse (ver dispose).
    _foco.addListener(() {
      if (!_foco.hasFocus) {
        widget.alCancelar();
      }
    });
  }

  @override
  void dispose() {
    final texto = _controlador.text;
    final cambio = texto != widget.textoInicial;

    if (!_terminado && cambio) {
      // Guardamos después de este cuadro: no se puede cambiar el estado
      // mientras Flutter está quitando el widget de la pantalla.
      final guardar = widget.alGuardarSinMover;
      WidgetsBinding.instance.addPostFrameCallback((_) => guardar(texto));
    }

    _controlador.dispose();
    _foco.dispose();
    super.dispose();
  }

  void _guardarYBajar(String texto) {
    _terminado = true;
    widget.alGuardar(texto);
  }

  void _cancelar() {
    _terminado = true; // Escape descarta lo escrito
    widget.alCancelar();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: anchoColumna,
      height: altoFila,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: ColoresUcal.primario, width: 2),
      ),
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _cancelar},
        child: TextField(
          controller: _controlador,
          focusNode: _foco,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: widget.pista,
            hintStyle: const TextStyle(fontSize: 12, color: ColoresUcal.textoSuave),
            filled: false,
            border: InputBorder.none,
            focusedBorder: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          ),
          onSubmitted: _guardarYBajar,
        ),
      ),
    );
  }
}

/// La celda donde Gemini está escribiendo ahora mismo.
class _CeldaConCursorIA extends StatelessWidget {
  final String texto;
  const _CeldaConCursorIA({required this.texto});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: anchoColumna,
      height: altoFila,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // La celda con borde azul y un brillo suave.
          Container(
            decoration: BoxDecoration(
              color: ColoresUcal.geminiAzul.withValues(alpha: 0.08),
              border: Border.all(color: ColoresUcal.geminiAzul, width: 2),
              boxShadow: [BoxShadow(color: ColoresUcal.geminiAzul.withValues(alpha: 0.35), blurRadius: 10)],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Text(texto, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const CursorParpadeante(),
              ],
            ),
          ),
          // La etiqueta "Gemini" encima, como el cursor de otra persona en Google Docs.
          Positioned(
            right: -2,
            top: -11,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                gradient: ColoresUcal.degradadoGemini,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome, size: 10, color: Colors.white),
                  SizedBox(width: 3),
                  Text(
                    'Gemini',
                    style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
