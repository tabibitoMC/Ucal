// Leyenda de colores: "■ Hombre  ■ Mujer".

import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'estilo_graficas.dart';

class Leyenda extends StatelessWidget {
  final List<String> nombres;

  /// Texto extra por elemento (ej: "35 %"). Puede ir vacío.
  final List<String> detalles;

  /// true = un elemento debajo del otro (al lado de un pastel).
  final bool vertical;

  const Leyenda({
    super.key,
    required this.nombres,
    this.detalles = const [],
    this.vertical = false,
  });

  @override
  Widget build(BuildContext context) {
    final elementos = <Widget>[];
    for (var i = 0; i < nombres.length; i++) {
      final detalle = i < detalles.length ? detalles[i] : '';
      elementos.add(_ElementoLeyenda(color: colorDeSerie(i), nombre: nombres[i], detalle: detalle));
    }

    if (vertical) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: elementos,
      );
    }
    return Wrap(spacing: 16, runSpacing: 6, children: elementos);
  }
}

class _ElementoLeyenda extends StatelessWidget {
  final Color color;
  final String nombre;
  final String detalle;

  const _ElementoLeyenda({required this.color, required this.nombre, required this.detalle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(width: 6),
          // Flexible: en celular un nombre largo se corta con "…" en vez de salirse.
          Flexible(
            child: Text(nombre, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5)),
          ),
          if (detalle.isNotEmpty) ...[
            const SizedBox(width: 6),
            Text(detalle, style: const TextStyle(fontSize: 12.5, color: ColoresUcal.textoSuave)),
          ],
        ],
      ),
    );
  }
}
