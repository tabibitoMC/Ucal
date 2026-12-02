// Barra superior blanca: título de la pantalla, nombre del archivo y botón de Gemini.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../estado/estado_navegacion.dart';
import '../../servicios/archivo_de_proyecto.dart';
import '../../servicios/importar_con_mensajes.dart';
import '../guia/tutorial_pantalla.dart';
import '../../estado/estado_proyecto.dart';
import '../../tema/colores.dart';
import '../asistente/avatar_gemini.dart';

const titulosDePagina = {
  Pagina.inicio: 'Inicio',
  Pagina.datos: 'Vista de datos',
  Pagina.variables: 'Vista de variables',
  Pagina.analisis: 'Estadísticas',
  Pagina.graficas: 'Gráficas',
  Pagina.probabilidad: 'Probabilidad',
  Pagina.resultados: 'Resultados',
  Pagina.ajustes: 'Ajustes',
};

class BarraSuperior extends StatelessWidget {
  /// En celular se muestra el botón ☰ para abrir el menú.
  final bool mostrarBotonMenu;

  const BarraSuperior({super.key, required this.mostrarBotonMenu});

  @override
  Widget build(BuildContext context) {
    final navegacion = context.watch<EstadoNavegacion>();

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: ColoresUcal.tarjeta,
        border: Border(bottom: BorderSide(color: ColoresUcal.borde)),
      ),
      child: Row(
        children: [
          if (mostrarBotonMenu)
            IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          const SizedBox(width: 8),
          // El título se recorta con "…" si la pantalla es angosta.
          Flexible(
            child: Text(
              titulosDePagina[navegacion.paginaActual]!,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(width: 16),
          if (!mostrarBotonMenu) const _MenuArchivo(compacto: false),
          const Spacer(),
          if (mostrarBotonMenu) const _MenuArchivo(compacto: true),
          IconButton(
            tooltip: 'Ayuda: ¿cómo se usa esta pantalla?',
            icon: const Icon(Icons.help_outline, color: ColoresUcal.textoSuave),
            onPressed: () => mostrarTutorial(context, navegacion.paginaActual),
          ),
          // En celular ya está el globo flotante; aquí solo en PC.
          if (!mostrarBotonMenu) ...[
            const SizedBox(width: 4),
            const _BotonGemini(),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

enum _AccionArchivo { nuevo, abrir, guardar, importar, exportarCsv, exportarConEtiquetas }

/// Menú "Archivo": muestra el nombre del proyecto (y si hay cambios sin
/// guardar) y al tocarlo ofrece nuevo, abrir, guardar, importar y exportar.
class _MenuArchivo extends StatelessWidget {
  /// En celular solo se muestra un ícono para ahorrar espacio.
  final bool compacto;

  const _MenuArchivo({required this.compacto});

  @override
  Widget build(BuildContext context) {
    final proyecto = context.watch<EstadoProyecto>();

    return PopupMenuButton<_AccionArchivo>(
      tooltip: 'Archivo: guardar, abrir, importar, exportar',
      position: PopupMenuPosition.under,
      onSelected: (accion) => _ejecutar(context, accion),
      itemBuilder: (context) => [
        _opcion(_AccionArchivo.nuevo, Icons.note_add_outlined, 'Nuevo proyecto', 'Empezar con la tabla vacía'),
        _opcion(_AccionArchivo.abrir, Icons.folder_open_outlined, 'Abrir proyecto…', 'Un archivo .ucal guardado antes'),
        _opcion(_AccionArchivo.guardar, Icons.save_outlined, 'Guardar proyecto…', 'Datos y variables en un .ucal'),
        const PopupMenuDivider(),
        _opcion(_AccionArchivo.importar, Icons.upload_file, 'Importar Excel/CSV…', 'Traer datos de otro programa'),
        _opcion(_AccionArchivo.exportarCsv, Icons.download_outlined, 'Exportar datos a CSV', 'Para abrir en Excel (con códigos)'),
        _opcion(
          _AccionArchivo.exportarConEtiquetas,
          Icons.download_outlined,
          'Exportar con etiquetas',
          'Igual, pero "Hombre" en vez de "1"',
        ),
      ],
      child: compacto ? _iconoCompacto(proyecto) : _etiqueta(proyecto),
    );
  }

  PopupMenuItem<_AccionArchivo> _opcion(_AccionArchivo accion, IconData icono, String titulo, String pista) {
    return PopupMenuItem(
      value: accion,
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: Icon(icono, color: ColoresUcal.primario),
        title: Text(titulo),
        subtitle: Text(pista, style: const TextStyle(fontSize: 11.5, color: ColoresUcal.textoSuave)),
      ),
    );
  }

  Widget _etiqueta(EstadoProyecto proyecto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: ColoresUcal.fondo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.description_outlined, size: 15, color: ColoresUcal.textoSuave),
          const SizedBox(width: 6),
          Text(proyecto.nombreArchivo, style: const TextStyle(fontSize: 13, color: ColoresUcal.textoSuave)),
          if (proyecto.hayCambiosSinGuardar)
            const Padding(
              padding: EdgeInsets.only(left: 6),
              child: Text('• sin guardar', style: TextStyle(fontSize: 12, color: ColoresUcal.ambar)),
            ),
          const Icon(Icons.arrow_drop_down, size: 18, color: ColoresUcal.textoSuave),
        ],
      ),
    );
  }

  Widget _iconoCompacto(EstadoProyecto proyecto) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Badge(
        isLabelVisible: proyecto.hayCambiosSinGuardar,
        backgroundColor: ColoresUcal.ambar,
        smallSize: 8,
        child: const Icon(Icons.folder_outlined, color: ColoresUcal.textoSuave),
      ),
    );
  }

  void _ejecutar(BuildContext context, _AccionArchivo accion) {
    switch (accion) {
      case _AccionArchivo.nuevo:
        nuevoProyecto(context);
      case _AccionArchivo.abrir:
        abrirProyecto(context);
      case _AccionArchivo.guardar:
        guardarProyecto(context);
      case _AccionArchivo.importar:
        importarArchivoConMensajes(context);
      case _AccionArchivo.exportarCsv:
        exportarDatosCsv(context, usarEtiquetas: false);
      case _AccionArchivo.exportarConEtiquetas:
        exportarDatosCsv(context, usarEtiquetas: true);
    }
  }
}

class _BotonGemini extends StatelessWidget {
  const _BotonGemini();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: ColoresUcal.degradadoGemini,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => context.read<EstadoNavegacion>().alternarAsistente(),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              children: [
                // La carita de Gemi, quieta (la animada está en el globo).
                CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.white,
                  child: AvatarGemini(tamano: 22, animado: false),
                ),
                SizedBox(width: 8),
                Text(
                  'Gemini',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
