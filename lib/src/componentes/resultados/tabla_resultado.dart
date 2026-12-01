// Dibuja una TablaResultado del backend como una tabla limpia.

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import '../../tema/tema_ucal.dart';

class VistaTablaResultado extends StatelessWidget {
  final TablaResultado tabla;

  const VistaTablaResultado({super.key, required this.tabla});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tabla.titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        // Desplazamiento horizontal por si la tabla es más ancha que la pantalla.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: ColoresUcal.borde),
              borderRadius: BorderRadius.circular(10),
            ),
            clipBehavior: Clip.antiAlias,
            child: DataTable(
              headingRowHeight: 40,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 40,
              headingRowColor: const WidgetStatePropertyAll(ColoresUcal.fondo),
              headingTextStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12.5,
                color: ColoresUcal.texto,
              ),
              dataTextStyle: const TextStyle(fontSize: 13, color: ColoresUcal.texto, fontFeatures: cifrasTabulares),
              columnSpacing: 28,
              columns: [
                for (final encabezado in tabla.encabezados) DataColumn(label: Text(encabezado)),
              ],
              rows: [
                for (final fila in tabla.filas)
                  DataRow(
                    cells: [
                      for (final celda in fila) DataCell(Text(celda)),
                    ],
                  ),
              ],
            ),
          ),
        ),
        if (tabla.nota.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              tabla.nota,
              style: const TextStyle(fontSize: 12, color: ColoresUcal.textoSuave),
            ),
          ),
      ],
    );
  }
}
