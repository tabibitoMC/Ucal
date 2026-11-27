// Tarjeta pequeña con un número grande (KPI), como las del inicio.

import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'tarjeta.dart';

class TarjetaIndicador extends StatelessWidget {
  final String titulo;
  final String valor;
  final String detalle;
  final IconData icono;
  final Color color;

  const TarjetaIndicador({
    super.key,
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
    this.detalle = '',
  });

  @override
  Widget build(BuildContext context) {
    return Tarjeta(
      relleno: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Círculo de color con el ícono.
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: ColoresUcal.texto,
                  ),
                ),
                if (detalle.isNotEmpty)
                  Text(
                    detalle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: color, fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
