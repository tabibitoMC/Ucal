// Ficha con los números del proyecto (casos, variables, etc.) en una sola
// hoja dividida en columnas, como el encabezado de una ficha de datos.
// En pantallas angostas se acomoda en 2 columnas.

import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import '../../tema/tema_ucal.dart';

class DatoDeFicha {
  final String valor;
  final String descripcion;

  const DatoDeFicha(this.valor, this.descripcion);
}

class FichaResumen extends StatelessWidget {
  final List<DatoDeFicha> datos;

  const FichaResumen({super.key, required this.datos});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) {
        final porFila = limites.maxWidth < 700 ? 2 : datos.length;

        // Partimos los datos en filas de [porFila] columnas.
        final filas = <Widget>[];
        for (var inicio = 0; inicio < datos.length; inicio += porFila) {
          if (inicio > 0) {
            filas.add(const Divider(height: 1, color: ColoresUcal.borde));
          }
          final fin = inicio + porFila > datos.length ? datos.length : inicio + porFila;
          filas.add(_FilaDeFicha(datos: datos.sublist(inicio, fin)));
        }

        return Container(
          decoration: BoxDecoration(
            color: ColoresUcal.tarjeta,
            borderRadius: BorderRadius.circular(radioTarjeta),
            border: Border.all(color: ColoresUcal.borde),
          ),
          child: Column(children: filas),
        );
      },
    );
  }
}

class _FilaDeFicha extends StatelessWidget {
  final List<DatoDeFicha> datos;

  const _FilaDeFicha({required this.datos});

  @override
  Widget build(BuildContext context) {
    final celdas = <Widget>[];
    for (var i = 0; i < datos.length; i++) {
      if (i > 0) {
        celdas.add(const VerticalDivider(width: 1, color: ColoresUcal.borde));
      }
      celdas.add(Expanded(child: _Celda(dato: datos[i])));
    }

    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: celdas),
    );
  }
}

class _Celda extends StatelessWidget {
  final DatoDeFicha dato;

  const _Celda({required this.dato});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dato.valor,
            style: const TextStyle(
              fontSize: 30,
              height: 1.1,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.8,
              color: ColoresUcal.texto,
              fontFeatures: cifrasTabulares,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dato.descripcion,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: ColoresUcal.textoSuave, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
