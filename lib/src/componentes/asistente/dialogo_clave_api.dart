// Diálogo que pide la clave de Gemini.
// Aparece al iniciar la app si todavía no hay una guardada.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_asistente.dart';
import '../../tema/colores.dart';

Future<void> mostrarDialogoClaveApi(BuildContext context) {
  return showDialog(
    context: context,
    builder: (_) => const DialogoClaveApi(),
  );
}

class DialogoClaveApi extends StatefulWidget {
  const DialogoClaveApi({super.key});

  @override
  State<DialogoClaveApi> createState() => _DialogoClaveApiState();
}

class _DialogoClaveApiState extends State<DialogoClaveApi> {
  final _controlador = TextEditingController();
  bool _ocultar = true;

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.auto_awesome, color: ColoresUcal.geminiAzul),
          SizedBox(width: 10),
          Text('Conectar con Gemini'),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pega tu clave de la API de Gemini. Se guarda cifrada solo en este '
              'dispositivo y nunca se sube a ningún lado.',
              style: TextStyle(color: ColoresUcal.textoSuave, height: 1.4),
            ),
            const SizedBox(height: 6),
            const Text(
              'La consigues gratis en aistudio.google.com → "Get API key".',
              style: TextStyle(color: ColoresUcal.textoSuave, fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controlador,
              obscureText: _ocultar,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Clave de API',
                prefixIcon: const Icon(Icons.vpn_key_outlined),
                suffixIcon: IconButton(
                  icon: Icon(_ocultar ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _ocultar = !_ocultar),
                ),
              ),
              onSubmitted: (_) => _guardar(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Ahora no'),
        ),
        FilledButton(
          onPressed: _guardar,
          child: const Text('Guardar'),
        ),
      ],
    );
  }

  Future<void> _guardar() async {
    final clave = _controlador.text.trim();
    if (clave.isEmpty) {
      return;
    }

    await context.read<EstadoAsistente>().guardarClave(clave);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}
