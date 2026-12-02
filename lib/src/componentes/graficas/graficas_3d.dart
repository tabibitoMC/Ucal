// Barras 3D y dispersión 3D. Se dibujan a mano con CustomPainter y
// Camara3D (ver camara_3d.dart). Regla de oro del dibujo 3D sencillo:
// pintar primero lo que está más lejos, así lo cercano queda encima.

import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../tema/colores.dart';
import 'camara_3d.dart';
import 'estilo_graficas.dart';
import 'leyenda.dart';

const _piso = -0.4; // altura del piso dentro del cubo de -0.5 a 0.5
const _techo = 0.2; // las barras más altas llegan aquí: más anchas que altas, como en SPSS
const _colorLineas = Color(0xFFDCE2DA);

// ---------------------------------------------------------------------------
// Barras 3D
// ---------------------------------------------------------------------------

class GraficaBarras3D extends StatelessWidget {
  final List<String> etiquetasX;

  /// Una serie por categoría de profundidad; valores en paralelo a [etiquetasX].
  final List<String> nombresZ;
  final List<List<double>> valores;
  final String tituloEjeX;
  final String tituloEjeZ;

  const GraficaBarras3D({
    super.key,
    required this.etiquetasX,
    required this.nombresZ,
    required this.valores,
    this.tituloEjeX = '',
    this.tituloEjeZ = '',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Girable3D(
            pintor: (giro, inclinacion) => _PintorBarras3D(this, giro, inclinacion),
          ),
        ),
        const SizedBox(height: 8),
        Leyenda(nombres: nombresZ),
      ],
    );
  }
}

/// Una barra lista para dibujar: su caja y su color.
class _Barra {
  final double x0, x1, z0, z1, alto;
  final Color color;

  _Barra(this.x0, this.x1, this.z0, this.z1, this.alto, this.color);

  Punto3D get centro => Punto3D((x0 + x1) / 2, (_piso + alto) / 2, (z0 + z1) / 2);
}

class _PintorBarras3D extends CustomPainter {
  final GraficaBarras3D datos;
  final double giro;
  final double inclinacion;

  _PintorBarras3D(this.datos, this.giro, this.inclinacion);

  @override
  void paint(Canvas lienzo, Size tamano) {
    lienzo.clipRect(Offset.zero & tamano); // nada se dibuja fuera de su espacio
    final camara = Camara3D(giro: giro, inclinacion: inclinacion, tamano: tamano);
    final columnas = datos.etiquetasX.length;
    final filas = datos.nombresZ.length;
    if (columnas == 0 || filas == 0) {
      return;
    }

    final maximo = _maximo(datos.valores);
    _dibujarPiso(lienzo, camara, columnas, filas);
    _dibujarEjeVertical(lienzo, camara, maximo);

    // Paso 1: armar todas las barras.
    final barras = <_Barra>[];
    for (var j = 0; j < filas; j++) {
      for (var i = 0; i < columnas; i++) {
        final valor = datos.valores[j][i];
        if (valor <= 0) {
          continue;
        }
        final ancho = 1 / columnas;
        final fondo = 1 / filas;
        final x0 = -0.5 + ancho * (i + 0.22);
        final z0 = -0.5 + fondo * (j + 0.22);
        final alto = _piso + (_techo - _piso) * valor / maximo;
        barras.add(_Barra(x0, x0 + ancho * 0.56, z0, z0 + fondo * 0.56, alto, colorDeSerie(j)));
      }
    }

    // Paso 2: de la más lejana a la más cercana.
    barras.sort((a, b) => camara.profundidad(a.centro).compareTo(camara.profundidad(b.centro)));
    for (final barra in barras) {
      _dibujarCaja(lienzo, camara, barra);
    }

    _dibujarEtiquetas(lienzo, camara, columnas, filas);
  }

  double _maximo(List<List<double>> valores) {
    var mayor = 1.0;
    for (final serie in valores) {
      for (final valor in serie) {
        mayor = max(mayor, valor);
      }
    }
    return mayor;
  }

  void _dibujarPiso(Canvas lienzo, Camara3D camara, int columnas, int filas) {
    final esquinas = [
      const Punto3D(-0.5, _piso, -0.5),
      const Punto3D(0.5, _piso, -0.5),
      const Punto3D(0.5, _piso, 0.5),
      const Punto3D(-0.5, _piso, 0.5),
    ];
    final piso = Path()..addPolygon([for (final p in esquinas) camara.proyectar(p)], true);
    lienzo.drawPath(piso, Paint()..color = const Color(0xFFF3F5F1));

    final linea = Paint()
      ..color = _colorLineas
      ..strokeWidth = 1;
    for (var i = 0; i <= columnas; i++) {
      final x = -0.5 + i / columnas;
      lienzo.drawLine(camara.proyectar(Punto3D(x, _piso, -0.5)), camara.proyectar(Punto3D(x, _piso, 0.5)), linea);
    }
    for (var j = 0; j <= filas; j++) {
      final z = -0.5 + j / filas;
      lienzo.drawLine(camara.proyectar(Punto3D(-0.5, _piso, z)), camara.proyectar(Punto3D(0.5, _piso, z)), linea);
    }
  }

  /// Eje de "Recuento" en la esquina del piso que queda más atrás.
  void _dibujarEjeVertical(Canvas lienzo, Camara3D camara, double maximo) {
    final esquina = _esquinaMasLejana(camara);
    final linea = Paint()
      ..color = ColoresUcal.textoSuave
      ..strokeWidth = 1;
    lienzo.drawLine(
      camara.proyectar(Punto3D(esquina.x, _piso, esquina.z)),
      camara.proyectar(Punto3D(esquina.x, _techo, esquina.z)),
      linea,
    );

    const marcas = 4;
    for (var k = 0; k <= marcas; k++) {
      final altura = _piso + (_techo - _piso) * k / marcas;
      final posicion = camara.proyectar(Punto3D(esquina.x, altura, esquina.z));
      lienzo.drawLine(posicion, posicion + const Offset(-4, 0), linea);
      escribirTexto(lienzo, numeroCorto(maximo * k / marcas), posicion + const Offset(-18, 0));
    }
  }

  Punto3D _esquinaMasLejana(Camara3D camara) {
    var lejana = const Punto3D(-0.5, _piso, -0.5);
    for (final esquina in const [Punto3D(0.5, _piso, -0.5), Punto3D(0.5, _piso, 0.5), Punto3D(-0.5, _piso, 0.5)]) {
      if (camara.profundidad(esquina) < camara.profundidad(lejana)) {
        lejana = esquina;
      }
    }
    return lejana;
  }

  /// Dibuja las caras de la caja que miran hacia quien observa, con una luz
  /// que viene de arriba: el techo más claro y los costados más oscuros.
  void _dibujarCaja(Canvas lienzo, Camara3D camara, _Barra b) {
    // Cada cara: sus 4 esquinas y hacia dónde apunta (su "normal").
    final caras = <(List<Punto3D>, Punto3D)>[
      ([Punto3D(b.x0, b.alto, b.z0), Punto3D(b.x1, b.alto, b.z0), Punto3D(b.x1, b.alto, b.z1), Punto3D(b.x0, b.alto, b.z1)], const Punto3D(0, 1, 0)),
      ([Punto3D(b.x0, _piso, b.z1), Punto3D(b.x1, _piso, b.z1), Punto3D(b.x1, b.alto, b.z1), Punto3D(b.x0, b.alto, b.z1)], const Punto3D(0, 0, 1)),
      ([Punto3D(b.x0, _piso, b.z0), Punto3D(b.x1, _piso, b.z0), Punto3D(b.x1, b.alto, b.z0), Punto3D(b.x0, b.alto, b.z0)], const Punto3D(0, 0, -1)),
      ([Punto3D(b.x1, _piso, b.z0), Punto3D(b.x1, _piso, b.z1), Punto3D(b.x1, b.alto, b.z1), Punto3D(b.x1, b.alto, b.z0)], const Punto3D(1, 0, 0)),
      ([Punto3D(b.x0, _piso, b.z0), Punto3D(b.x0, _piso, b.z1), Punto3D(b.x0, b.alto, b.z1), Punto3D(b.x0, b.alto, b.z0)], const Punto3D(-1, 0, 0)),
    ];

    final borde = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = Colors.white.withValues(alpha: 0.5);

    for (final (esquinas, normal) in caras) {
      final normalGirada = camara.girar(normal);
      if (normalGirada.z <= 0) {
        continue; // la cara mira hacia atrás: no se ve
      }
      // Luz: 1 = de frente arriba, menos = de costado.
      final luz = 0.62 + 0.38 * max(0, normalGirada.y * 0.8 + normalGirada.z * 0.4);
      final color = Color.lerp(Colors.black, b.color, luz.clamp(0.0, 1.0))!;
      final cara = Path()..addPolygon([for (final p in esquinas) camara.proyectar(p)], true);
      lienzo.drawPath(cara, Paint()..color = color);
      lienzo.drawPath(cara, borde);
    }
  }

  /// Nombres de las categorías junto a dos bordes del piso.
  void _dibujarEtiquetas(Canvas lienzo, Camara3D camara, int columnas, int filas) {
    for (var i = 0; i < columnas; i++) {
      final x = -0.5 + (i + 0.5) / columnas;
      escribirTexto(lienzo, datos.etiquetasX[i], camara.proyectar(Punto3D(x, _piso, 0.62)));
    }
    // En pantallas chicas con muchas filas los nombres se encimarían:
    // ahí basta la leyenda de abajo.
    final caben = camara.tamano.width >= 500 || filas <= 4;
    for (var j = 0; caben && j < filas; j++) {
      final z = -0.5 + (j + 0.5) / filas;
      escribirTexto(lienzo, datos.nombresZ[j], camara.proyectar(Punto3D(0.64, _piso, z)),
          color: colorDeSerie(j), negrita: true);
    }
    escribirTexto(lienzo, datos.tituloEjeX, camara.proyectar(const Punto3D(0, _piso, 0.8)), tamano: 12, negrita: true);
  }

  @override
  bool shouldRepaint(_PintorBarras3D anterior) => anterior.giro != giro || anterior.inclinacion != inclinacion;
}

// ---------------------------------------------------------------------------
// Dispersión 3D
// ---------------------------------------------------------------------------

class GraficaDispersion3D extends StatelessWidget {
  final List<double> x;
  final List<double> y;
  final List<double> z;
  final String tituloEjeX;
  final String tituloEjeY;
  final String tituloEjeZ;

  const GraficaDispersion3D({
    super.key,
    required this.x,
    required this.y,
    required this.z,
    this.tituloEjeX = '',
    this.tituloEjeY = '',
    this.tituloEjeZ = '',
  });

  @override
  Widget build(BuildContext context) {
    return Girable3D(pintor: (giro, inclinacion) => _PintorDispersion3D(this, giro, inclinacion));
  }
}

/// Lleva un valor de [minimo..maximo] a [-0.5..0.5] (el tamaño del cubo).
double _normalizar(double valor, double minimo, double maximo) {
  if (maximo == minimo) {
    return 0;
  }
  return (valor - minimo) / (maximo - minimo) - 0.5;
}

class _PintorDispersion3D extends CustomPainter {
  final GraficaDispersion3D datos;
  final double giro;
  final double inclinacion;

  _PintorDispersion3D(this.datos, this.giro, this.inclinacion);

  @override
  void paint(Canvas lienzo, Size tamano) {
    lienzo.clipRect(Offset.zero & tamano); // nada se dibuja fuera de su espacio
    final camara = Camara3D(giro: giro, inclinacion: inclinacion, tamano: tamano);
    _dibujarCubo(lienzo, camara);

    final minX = datos.x.reduce(min), maxX = datos.x.reduce(max);
    final minY = datos.y.reduce(min), maxY = datos.y.reduce(max);
    final minZ = datos.z.reduce(min), maxZ = datos.z.reduce(max);

    // Paso 1: cada caso en el cubo.
    final puntos = <Punto3D>[];
    for (var i = 0; i < datos.x.length; i++) {
      puntos.add(Punto3D(
        _normalizar(datos.x[i], minX, maxX),
        _normalizar(datos.y[i], minY, maxY),
        _normalizar(datos.z[i], minZ, maxZ),
      ));
    }

    // Paso 2: sombra en el piso (ayuda a ver la profundidad) y luego los
    // puntos, de atrás hacia adelante; los cercanos más intensos.
    puntos.sort((a, b) => camara.profundidad(a).compareTo(camara.profundidad(b)));
    final sombra = Paint()..color = ColoresUcal.texto.withValues(alpha: 0.08);
    for (final p in puntos) {
      lienzo.drawCircle(camara.proyectar(Punto3D(p.x, -0.5, p.z)), 2.5, sombra);
    }
    for (final p in puntos) {
      final cercania = (camara.profundidad(p) + 0.9) / 1.8; // de 0 (lejos) a 1 (cerca)
      final centro = camara.proyectar(p);
      lienzo.drawCircle(centro, 4.5, Paint()..color = ColoresUcal.primario.withValues(alpha: 0.35 + 0.6 * cercania.clamp(0, 1)));
      lienzo.drawCircle(centro, 4.5, Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = Colors.white);
    }

    _dibujarEjes(lienzo, camara, minX, maxX, minY, maxY, minZ, maxZ);
  }

  /// Las 12 aristas del cubo, finas.
  void _dibujarCubo(Canvas lienzo, Camara3D camara) {
    final linea = Paint()
      ..color = _colorLineas
      ..strokeWidth = 1;
    const valores = [-0.5, 0.5];
    for (final a in valores) {
      for (final b in valores) {
        lienzo.drawLine(camara.proyectar(Punto3D(-0.5, a, b)), camara.proyectar(Punto3D(0.5, a, b)), linea);
        lienzo.drawLine(camara.proyectar(Punto3D(a, -0.5, b)), camara.proyectar(Punto3D(a, 0.5, b)), linea);
        lienzo.drawLine(camara.proyectar(Punto3D(a, b, -0.5)), camara.proyectar(Punto3D(a, b, 0.5)), linea);
      }
    }
  }

  /// Nombre de cada eje y sus valores mínimo y máximo en las puntas.
  void _dibujarEjes(Canvas lienzo, Camara3D camara, double minX, double maxX, double minY, double maxY, double minZ, double maxZ) {
    void eje(String titulo, double minimo, double maximo, Punto3D desde, Punto3D hasta, Punto3D lugarTitulo) {
      escribirTexto(lienzo, numeroCorto(minimo), camara.proyectar(desde));
      escribirTexto(lienzo, numeroCorto(maximo), camara.proyectar(hasta));
      escribirTexto(lienzo, titulo, camara.proyectar(lugarTitulo), tamano: 12, negrita: true, color: ColoresUcal.texto);
    }

    eje(datos.tituloEjeX, minX, maxX, const Punto3D(-0.5, -0.58, 0.58), const Punto3D(0.5, -0.58, 0.58), const Punto3D(0, -0.68, 0.68));
    eje(datos.tituloEjeY, minY, maxY, const Punto3D(-0.6, -0.5, 0.5), const Punto3D(-0.6, 0.5, 0.5), const Punto3D(-0.62, 0.62, 0.5));
    eje(datos.tituloEjeZ, minZ, maxZ, const Punto3D(0.6, -0.58, -0.5), const Punto3D(0.6, -0.58, 0.5), const Punto3D(0.72, -0.68, 0));
  }

  @override
  bool shouldRepaint(_PintorDispersion3D anterior) => anterior.giro != giro || anterior.inclinacion != inclinacion;
}
