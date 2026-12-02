// Lista de análisis o gráficas como el índice de un libro de estadística:
// cada categoría es una hoja blanca y cada opción, un renglón con su
// nombre, qué hace y una pregunta de ejemplo para saber cuándo usarla.
//
// La usan las pantallas "Estadísticas" y "Gráficas".

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import '../../tema/tema_ucal.dart';
import '../guia/pregunta_de_ejemplo.dart';

class IndiceCatalogo extends StatelessWidget {
  final List<DefinicionAnalisis> catalogo;
  final Map<String, IconData> iconos;
  final ValueChanged<DefinicionAnalisis> alElegir;

  const IndiceCatalogo({
    super.key,
    required this.catalogo,
    required this.iconos,
    required this.alElegir,
  });

  @override
  Widget build(BuildContext context) {
    // Agrupamos por categoría, en el orden del catálogo.
    final porCategoria = <String, List<DefinicionAnalisis>>{};
    for (final definicion in catalogo) {
      porCategoria.putIfAbsent(definicion.categoria, () => []);
      porCategoria[definicion.categoria]!.add(definicion);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final categoria in porCategoria.keys) ...[
          _TituloCategoria(titulo: categoria, cantidad: porCategoria[categoria]!.length),
          const SizedBox(height: 10),
          _HojaDeCategoria(
            opciones: porCategoria[categoria]!,
            iconos: iconos,
            alElegir: alElegir,
          ),
          const SizedBox(height: 28),
        ],
      ],
    );
  }
}

class _TituloCategoria extends StatelessWidget {
  final String titulo;
  final int cantidad;

  const _TituloCategoria({required this.titulo, required this.cantidad});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Flexible(child: Text(titulo, style: Theme.of(context).textTheme.titleLarge)),
        const SizedBox(width: 10),
        Text(
          cantidad == 1 ? '1 opción' : '$cantidad opciones',
          style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 13),
        ),
      ],
    );
  }
}

class _HojaDeCategoria extends StatelessWidget {
  final List<DefinicionAnalisis> opciones;
  final Map<String, IconData> iconos;
  final ValueChanged<DefinicionAnalisis> alElegir;

  const _HojaDeCategoria({
    required this.opciones,
    required this.iconos,
    required this.alElegir,
  });

  @override
  Widget build(BuildContext context) {
    final renglones = <Widget>[];
    for (var i = 0; i < opciones.length; i++) {
      if (i > 0) {
        renglones.add(const Divider(height: 1, indent: 64, color: ColoresUcal.borde));
      }
      renglones.add(_Renglon(
        definicion: opciones[i],
        icono: iconos[opciones[i].id] ?? Icons.functions,
        alTocar: () => alElegir(opciones[i]),
      ));
    }

    return Material(
      color: ColoresUcal.tarjeta,
      borderRadius: BorderRadius.circular(radioTarjeta),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radioTarjeta),
          border: Border.all(color: ColoresUcal.borde),
        ),
        child: Column(children: renglones),
      ),
    );
  }
}

class _Renglon extends StatelessWidget {
  final DefinicionAnalisis definicion;
  final IconData icono;
  final VoidCallback alTocar;

  const _Renglon({required this.definicion, required this.icono, required this.alTocar});

  @override
  Widget build(BuildContext context) {
    // En pantallas anchas la pregunta de ejemplo va a la derecha;
    // en angostas, debajo de la descripción.
    final esAncho = MediaQuery.sizeOf(context).width >= 1100;

    final nombreYDescripcion = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(definicion.nombre, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        const SizedBox(height: 2),
        Text(
          definicion.descripcion,
          style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 13, height: 1.4),
        ),
        if (!esAncho) ...[
          const SizedBox(height: 8),
          PreguntaDeEjemplo(pregunta: definicion.ejemplo),
        ],
      ],
    );

    return InkWell(
      onTap: alTocar,
      hoverColor: ColoresUcal.primarioSuave.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Icon(icono, size: 22, color: ColoresUcal.primario),
            const SizedBox(width: 24),
            Expanded(flex: 5, child: nombreYDescripcion),
            if (esAncho) ...[
              const SizedBox(width: 24),
              Expanded(flex: 4, child: PreguntaDeEjemplo(pregunta: definicion.ejemplo)),
            ],
            const SizedBox(width: 12),
            const Icon(Icons.chevron_right, color: ColoresUcal.textoSuave),
          ],
        ),
      ),
    );
  }
}
