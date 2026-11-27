// Diagrama de caja (boxplot). La librería de gráficas no lo trae, así que lo
// dibujamos nosotros con un CustomPainter (un "lienzo" donde pintamos líneas).
//
//        o        <- valor atípico
//        ┬        <- bigote superior
//      ┌───┐      <- Q3
//      │───│      <- mediana
//      └───┘      <- Q1
//        ┴        <- bigote inferior

import 'package:backend/backend.dart';
import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'estilo_graficas.dart';

class DiagramaCaja extends StatelessWidget {
  final List<ResumenCaja> cajas;
  final String tituloEjeY;

  const DiagramaCaja({super.key, required this.cajas, this.tituloEjeY = ''});

  @override
  Widget build(BuildContext context) {
    // El lienzo no hereda la fuente de la app: se la pasamos nosotros.
    final estiloTexto = DefaultTextStyle.of(context).style.merge(estiloEjes);

    return Row(
      children: [
        // Título del eje Y, girado como en las otras gráficas.
        if (tituloEjeY.isNotEmpty)
          RotatedBox(
            quarterTurns: 3,
            child: Text(tituloEjeY, style: estiloTituloEje),
          ),
        Expanded(
          child: CustomPaint(
            painter: _PintorDeCajas(cajas, estiloTexto),
            size: Size.infinite,
          ),
        ),
      ],
    );
  }
}

class _PintorDeCajas extends CustomPainter {
  final List<ResumenCaja> cajas;
  final TextStyle estiloTexto;

  _PintorDeCajas(this.cajas, this.estiloTexto);

  // Espacio para los números del eje (izquierda) y los nombres (abajo).
  static const _margenIzquierdo = 44.0;
  static const _margenInferior = 26.0;
  static const _margenSuperior = 8.0;

  @override
  void paint(Canvas lienzo, Size tamano) {
    final area = Rect.fromLTRB(
      _margenIzquierdo,
      _margenSuperior,
      tamano.width,
      tamano.height - _margenInferior,
    );

    final escala = _EscalaVertical.desde(cajas, area);

    _pintarCuadricula(lienzo, area, escala);

    // Cada caja ocupa un "carril" del mismo ancho.
    final anchoCarril = area.width / cajas.length;
    for (var i = 0; i < cajas.length; i++) {
      final centroX = area.left + anchoCarril * (i + 0.5);
      final anchoCaja = (anchoCarril * 0.4).clamp(20.0, 90.0);
      _pintarCaja(lienzo, cajas[i], centroX, anchoCaja, escala, colorDeSerie(i));
      _pintarTexto(lienzo, recortarEtiqueta(cajas[i].etiqueta), Offset(centroX, area.bottom + 8), centrado: true);
    }
  }

  void _pintarCuadricula(Canvas lienzo, Rect area, _EscalaVertical escala) {
    final pincel = Paint()
      ..color = ColoresUcal.borde
      ..strokeWidth = 1;

    for (final valor in escala.marcas()) {
      final y = escala.aPixel(valor);
      lienzo.drawLine(Offset(area.left, y), Offset(area.right, y), pincel);
      _pintarTexto(lienzo, numeroCorto(valor), Offset(area.left - 6, y - 7), alineadoDerecha: true);
    }
  }

  void _pintarCaja(
    Canvas lienzo,
    ResumenCaja caja,
    double centroX,
    double ancho,
    _EscalaVertical escala,
    Color color,
  ) {
    final borde = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final relleno = Paint()..color = color.withValues(alpha: 0.18);

    final izquierda = centroX - ancho / 2;
    final derecha = centroX + ancho / 2;
    final yQ1 = escala.aPixel(caja.q1);
    final yQ3 = escala.aPixel(caja.q3);
    final yMediana = escala.aPixel(caja.mediana);
    final yBigoteInferior = escala.aPixel(caja.bigoteInferior);
    final yBigoteSuperior = escala.aPixel(caja.bigoteSuperior);

    // Bigotes: línea vertical + "tapita" horizontal en cada punta.
    lienzo.drawLine(Offset(centroX, yQ3), Offset(centroX, yBigoteSuperior), borde);
    lienzo.drawLine(Offset(centroX, yQ1), Offset(centroX, yBigoteInferior), borde);
    final tapa = ancho / 4;
    lienzo.drawLine(Offset(centroX - tapa, yBigoteSuperior), Offset(centroX + tapa, yBigoteSuperior), borde);
    lienzo.drawLine(Offset(centroX - tapa, yBigoteInferior), Offset(centroX + tapa, yBigoteInferior), borde);

    // La caja de Q1 a Q3.
    final rectangulo = Rect.fromLTRB(izquierda, yQ3, derecha, yQ1);
    final cajaRedondeada = RRect.fromRectAndRadius(rectangulo, const Radius.circular(4));
    lienzo.drawRRect(cajaRedondeada, relleno);
    lienzo.drawRRect(cajaRedondeada, borde);

    // La mediana, más gruesa.
    final pincelMediana = Paint()
      ..color = color
      ..strokeWidth = 3;
    lienzo.drawLine(Offset(izquierda, yMediana), Offset(derecha, yMediana), pincelMediana);

    // Los atípicos como círculos vacíos.
    for (final atipico in caja.atipicos) {
      lienzo.drawCircle(Offset(centroX, escala.aPixel(atipico)), 4, borde);
    }
  }

  void _pintarTexto(
    Canvas lienzo,
    String texto,
    Offset posicion, {
    bool centrado = false,
    bool alineadoDerecha = false,
  }) {
    final pintor = TextPainter(
      text: TextSpan(text: texto, style: estiloTexto),
      textDirection: TextDirection.ltr,
    )..layout();

    var x = posicion.dx;
    if (centrado) {
      x -= pintor.width / 2;
    }
    if (alineadoDerecha) {
      x -= pintor.width;
    }
    pintor.paint(lienzo, Offset(x, posicion.dy));
  }

  @override
  bool shouldRepaint(_PintorDeCajas anterior) {
    return anterior.cajas != cajas;
  }
}

/// Convierte valores (ej: nota 15) en posición vertical en pantalla (píxeles).
class _EscalaVertical {
  final double minimo;
  final double maximo;
  final Rect area;

  _EscalaVertical(this.minimo, this.maximo, this.area);

  /// Busca el valor más bajo y más alto de todas las cajas (incluidos atípicos)
  /// y deja un margen de 8 % arriba y abajo.
  static _EscalaVertical desde(List<ResumenCaja> cajas, Rect area) {
    var minimo = cajas.first.bigoteInferior;
    var maximo = cajas.first.bigoteSuperior;

    for (final caja in cajas) {
      final valores = [caja.bigoteInferior, caja.bigoteSuperior, ...caja.atipicos];
      for (final valor in valores) {
        if (valor < minimo) {
          minimo = valor;
        }
        if (valor > maximo) {
          maximo = valor;
        }
      }
    }

    var margen = (maximo - minimo) * 0.08;
    if (margen == 0) {
      margen = 1;
    }
    return _EscalaVertical(minimo - margen, maximo + margen, area);
  }

  /// Valor -> píxel. Los valores altos van arriba (píxel pequeño).
  double aPixel(double valor) {
    final proporcion = (valor - minimo) / (maximo - minimo);
    return area.bottom - proporcion * area.height;
  }

  /// Unas 5 marcas "redondas" para la cuadrícula (ej: 10, 12, 14, 16, 18).
  List<double> marcas() {
    final paso = _pasoRedondo((maximo - minimo) / 5);
    final primera = (minimo / paso).ceil() * paso;

    final marcas = <double>[];
    for (var valor = primera; valor <= maximo; valor += paso) {
      marcas.add(valor);
    }
    return marcas;
  }

  /// Redondea un paso a 1, 2 o 5 por una potencia de 10 (ej: 3.7 -> 5, 0.13 -> 0.2).
  static double _pasoRedondo(double paso) {
    var potencia = 1.0;
    while (paso >= potencia * 10) {
      potencia *= 10;
    }
    while (paso < potencia) {
      potencia /= 10;
    }

    final relativo = paso / potencia;
    if (relativo <= 1) {
      return potencia;
    }
    if (relativo <= 2) {
      return 2 * potencia;
    }
    if (relativo <= 5) {
      return 5 * potencia;
    }
    return 10 * potencia;
  }
}
