// Ajustes: clave de Gemini, modelo y velocidad del cursor.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../componentes/asistente/dialogo_clave_api.dart';
import '../componentes/comunes/tarjeta.dart';
import '../componentes/guia/descripcion_pantalla.dart';
import '../estado/estado_guia.dart';
import '../estado/estado_navegacion.dart';
import '../estado/estado_asistente.dart';
import '../estado/estado_proyecto.dart';
import '../tema/colores.dart';

class PantallaAjustes extends StatelessWidget {
  const PantallaAjustes({super.key});

  @override
  Widget build(BuildContext context) {
    final asistente = context.watch<EstadoAsistente>();

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const DescripcionPantalla(pagina: Pagina.ajustes),
        const SizedBox(height: 20),
        Tarjeta(
          titulo: 'Asistente Gemini',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  asistente.tieneClave ? Icons.check_circle : Icons.key_off_outlined,
                  color: asistente.tieneClave ? ColoresUcal.verde : ColoresUcal.textoSuave,
                ),
                title: Text(asistente.tieneClave ? 'Clave guardada' : 'Sin clave'),
                subtitle: Text(
                  asistente.tieneClave
                      ? _ocultarClave(asistente.claveApi!)
                      : 'El asistente está desactivado',
                ),
                trailing: Wrap(
                  spacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => mostrarDialogoClaveApi(context),
                      child: Text(asistente.tieneClave ? 'Cambiar' : 'Ingresar'),
                    ),
                    if (asistente.tieneClave)
                      TextButton(
                        onPressed: asistente.borrarClave,
                        child: const Text('Borrar', style: TextStyle(color: ColoresUcal.coral)),
                      ),
                  ],
                ),
              ),
              const Divider(height: 28),
              DropdownButtonFormField<String>(
                isExpanded: true, // los textos largos se cortan con … en vez de salirse
                initialValue: modelosDisponibles.contains(asistente.modelo)
                    ? asistente.modelo
                    : modeloPorDefecto,
                decoration: const InputDecoration(
                  labelText: 'Modelo',
                  helperText: 'Si Google cambia los nombres de modelos, elige otro aquí.',
                ),
                items: [
                  for (final modelo in modelosDisponibles)
                    DropdownMenuItem(value: modelo, child: Text(modelo, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (modelo) => asistente.cambiarModelo(modelo!),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Tarjeta(
          titulo: 'Proyecto',
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.restart_alt, color: ColoresUcal.coral),
              label: const Text('Nuevo proyecto (borra datos y resultados)'),
              onPressed: () => _confirmarNuevoProyecto(context),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Tarjeta(
          titulo: 'Ayuda',
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.school_outlined),
              label: const Text('Volver a ver los tutoriales de cada pantalla'),
              onPressed: () => _reiniciarTutoriales(context),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _reiniciarTutoriales(BuildContext context) async {
    await context.read<EstadoGuia>().reiniciar();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Listo: al entrar a cada pantalla verás su guía otra vez.')),
      );
    }
  }

  /// Muestra solo el inicio y el final de la clave: "AIzaS••••••x9Zq"
  String _ocultarClave(String clave) {
    if (clave.length <= 10) {
      return '••••••';
    }
    return '${clave.substring(0, 5)}••••••${clave.substring(clave.length - 4)}';
  }

  Future<void> _confirmarNuevoProyecto(BuildContext context) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (contextoDialogo) => AlertDialog(
        title: const Text('¿Empezar un proyecto nuevo?'),
        content: const Text('Se borrarán la tabla de datos y todos los resultados.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(contextoDialogo).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ColoresUcal.coral),
            onPressed: () => Navigator.of(contextoDialogo).pop(true),
            child: const Text('Borrar todo'),
          ),
        ],
      ),
    );

    if (confirmado == true && context.mounted) {
      context.read<EstadoProyecto>().nuevoProyecto();
    }
  }
}
