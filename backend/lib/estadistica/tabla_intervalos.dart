// Tabla de frecuencias por intervalos (datos cuantitativos agrupados).
// Es la tabla que se pide en los trabajos del curso: Li, Ls, xi, fi, Fi, hi, Hi
// y porcentajes, más la media, mediana y moda calculadas con las fórmulas
// de datos agrupados.

import 'dart:math';

import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'intervalos_de_clase.dart';
import 'formato.dart';

Resultado analizarTablaPorIntervalos(Dataset datos, int columna) {
  final variable = datos.variables[columna];
  final valores = datos.columnaComoNumeros(columna);
  final titulo = 'Tabla por intervalos: ${variable.nombreVisible}';

  if (valores.length < 5) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['Se necesitan al menos 5 valores numéricos (hay ${valores.length}).'],
    );
  }

  final tabla = construirIntervalosDeClase(valores);
  final d = tabla.decimales;

  // Paso 1: la tabla de frecuencias con todas sus columnas.
  final filas = <List<String>>[];
  final etiquetas = <String>[];
  final alturas = <double>[];
  var acumulada = 0;

  for (var i = 0; i < tabla.intervalos.length; i++) {
    final intervalo = tabla.intervalos[i];
    final fi = intervalo.frecuencia;
    acumulada += fi;
    final hi = fi / tabla.n;
    final hiAcumulada = acumulada / tabla.n;
    final esUltimo = i == tabla.intervalos.length - 1;
    final texto = _textoIntervalo(intervalo, d, esUltimo);

    filas.add([
      '${i + 1}',
      texto,
      formatearCorto(intervalo.marca),
      '$fi',
      '$acumulada',
      formatear(hi, decimales: 4),
      formatear(hiAcumulada, decimales: 4),
      formatear(hi * 100, decimales: 2),
      formatear(hiAcumulada * 100, decimales: 2),
    ]);
    etiquetas.add(texto);
    alturas.add(fi.toDouble());
  }
  filas.add(['', 'Total', '', '${tabla.n}', '', '1.0000', '', '100.00', '']);

  final tablaFrecuencias = TablaResultado(
    titulo: 'Distribución de frecuencias de ${variable.nombreVisible}',
    encabezados: ['i', 'Intervalo [Li ; Ls>', 'xi', 'fi', 'Fi', 'hi', 'Hi', 'hi %', 'Hi %'],
    filas: filas,
  );

  // Paso 2: medidas de tendencia central y dispersión para datos agrupados.
  final media = mediaAgrupada(tabla);
  final mediana = medianaAgrupada(tabla);
  final moda = modaAgrupada(tabla);
  final varianza = varianzaAgrupada(tabla);
  final desviacion = sqrt(varianza);
  final cv = desviacion / media * 100;

  final tablaMedidas = TablaResultado(
    titulo: 'Medidas para datos agrupados',
    encabezados: ['Medida', 'Valor'],
    filas: [
      ['Media (x̄)', formatear(media)],
      ['Mediana (Me)', formatear(mediana)],
      ['Moda (Mo)', formatear(moda)],
      ['Varianza (s²)', formatear(varianza)],
      ['Desviación estándar (s)', formatear(desviacion)],
      ['Coeficiente de variación (CV)', '${formatear(cv, decimales: 2)} %'],
    ],
  );

  return Resultado(
    titulo: titulo,
    tablas: [tablaFrecuencias, tablaMedidas],
    pasos: _pasos(tabla, media, mediana, moda, varianza),
    advertencias: [
      'Las medidas de datos agrupados usan las marcas de clase, por eso pueden '
          'diferir un poco de las de "Descriptivos" (que usa los datos originales).',
    ],
    interpretacion: _interpretar(variable.nombreVisible, tabla, media, mediana, moda, cv),
    grafica: DatosGrafica(
      tipo: TipoGrafica.barras,
      titulo: 'Histograma por intervalos de ${variable.nombreVisible}',
      tituloEjeX: variable.nombreVisible,
      tituloEjeY: 'Frecuencia (fi)',
      etiquetas: etiquetas,
      alturas: alturas,
      barrasJuntas: true,
    ),
  );
}

/// "[17 ; 19>" o, en el último intervalo, "[25 ; 27]".
String _textoIntervalo(IntervaloDeClase intervalo, int decimales, bool esUltimo) {
  final desde = intervalo.limiteInferior.toStringAsFixed(decimales);
  final hasta = intervalo.limiteSuperior.toStringAsFixed(decimales);
  final cierre = esUltimo ? ']' : '>';
  return '[$desde ; $hasta$cierre';
}

List<PasoSolucion> _pasos(
  TablaDeIntervalos tabla,
  double media,
  double mediana,
  double moda,
  double varianza,
) {
  final iMediana = indiceDeClasePorPosicion(tabla, tabla.n / 2);
  final claseMediana = tabla.intervalos[iMediana];
  final iModa = indiceDeClaseModal(tabla);
  final claseModal = tabla.intervalos[iModa];
  final fAnterior = iModa > 0 ? tabla.intervalos[iModa - 1].frecuencia : 0;
  final fSiguiente = iModa < tabla.k - 1 ? tabla.intervalos[iModa + 1].frecuencia : 0;
  final a = formatearValor(tabla.amplitud);

  return [
    PasoSolucion(
      titulo: 'Rango',
      formula: 'R = Xmáx - Xmín',
      sustitucion: 'R = ${formatearValor(tabla.maximo)} - ${formatearValor(tabla.minimo)}',
      valor: formatearValor(tabla.rango),
    ),
    PasoSolucion(
      titulo: 'Número de intervalos (Sturges)',
      formula: 'k = 1 + 3.322 · log(n)',
      sustitucion: 'k = 1 + 3.322 · log(${tabla.n}) = ${formatear(tabla.kExacto)}',
      valor: '${tabla.kSturges}',
      explicacion: 'Se redondea al entero más cercano.',
    ),
    PasoSolucion(
      titulo: 'Amplitud',
      formula: 'A = R / k',
      sustitucion: 'A = ${formatearValor(tabla.rango)} / ${tabla.kSturges} = ${formatear(tabla.amplitudExacta)}',
      valor: a,
      explicacion: 'Se redondea hacia arriba (a la precisión de los datos) para que '
          'el último intervalo incluya al máximo.',
    ),
    if (tabla.k < tabla.kSturges)
      PasoSolucion(
        titulo: 'Ajuste de k',
        formula: 'k = R / A (redondeado hacia arriba)',
        sustitucion: 'k = ${formatearValor(tabla.rango)} / $a',
        valor: '${tabla.k}',
        explicacion: 'Con la amplitud redondeada bastan ${tabla.k} intervalos para llegar al '
            'máximo; con ${tabla.kSturges} los últimos quedarían vacíos.',
      ),
    PasoSolucion(
      titulo: 'Media agrupada',
      formula: 'x̄ = Σ xi·fi / n',
      sustitucion: 'x̄ = ${formatear(media * tabla.n)} / ${tabla.n}',
      valor: formatear(media),
      explicacion: 'Cada dato se reemplaza por la marca de clase (xi) de su intervalo.',
    ),
    PasoSolucion(
      titulo: 'Mediana agrupada',
      formula: 'Me = Li + A · (n/2 - Fi-1) / fi',
      sustitucion: 'Me = ${formatearValor(claseMediana.limiteInferior)} + $a · '
          '(${formatearValor(tabla.n / 2)} - ${acumuladaAnterior(tabla, iMediana)}) / ${claseMediana.frecuencia}',
      valor: formatear(mediana),
      explicacion: 'La clase mediana es la primera cuya Fi llega a n/2 (intervalo ${iMediana + 1}).',
    ),
    PasoSolucion(
      titulo: 'Moda agrupada',
      formula: 'Mo = Li + A · d1 / (d1 + d2)',
      sustitucion: 'd1 = ${claseModal.frecuencia} - $fAnterior, d2 = ${claseModal.frecuencia} - $fSiguiente; '
          'Mo = ${formatearValor(claseModal.limiteInferior)} + $a · '
          '${claseModal.frecuencia - fAnterior} / ${claseModal.frecuencia - fAnterior + claseModal.frecuencia - fSiguiente}',
      valor: formatear(moda),
      explicacion: 'La clase modal es la de mayor fi (intervalo ${iModa + 1}).',
    ),
    PasoSolucion(
      titulo: 'Varianza agrupada',
      formula: 's² = Σ fi·(xi - x̄)² / (n - 1)',
      sustitucion: 's² = ${formatear(varianza * (tabla.n - 1))} / ${tabla.n - 1}',
      valor: formatear(varianza),
    ),
  ];
}

String _interpretar(
  String nombre,
  TablaDeIntervalos tabla,
  double media,
  double mediana,
  double moda,
  double cv,
) {
  final iModa = indiceDeClaseModal(tabla);
  final claseModal = tabla.intervalos[iModa];
  final porcentajeModal = claseModal.frecuencia / tabla.n * 100;
  final textoModal = _textoIntervalo(claseModal, tabla.decimales, iModa == tabla.k - 1);

  return 'Los ${tabla.n} datos de $nombre se agruparon en ${tabla.k} intervalos de amplitud '
      '${formatearValor(tabla.amplitud)}. El intervalo con más casos es $textoModal '
      '(${claseModal.frecuencia} casos, ${formatear(porcentajeModal, decimales: 1)} %). '
      'El valor promedio es ${formatear(media, decimales: 2)}, la mitad de los casos está por '
      'debajo de ${formatear(mediana, decimales: 2)} y el valor más frecuente es '
      '${formatear(moda, decimales: 2)}. ${describirCoeficienteDeVariacion(cv)}';
}
