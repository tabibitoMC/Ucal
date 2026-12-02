// Descriptivos de una variable numérica separados por grupos, y comparación
// de la dispersión con el coeficiente de variación (CV).
// Pregunta típica: "¿En qué establecimiento los tiempos de espera son más homogéneos?"

import '../graficas/agrupar.dart';
import '../graficas/graficas_numericas.dart';
import '../modelos/dataset.dart';
import '../modelos/resultado.dart';
import 'calculos_basicos.dart';
import 'formato.dart';

Resultado analizarDescriptivosPorGrupo(Dataset datos, int columna, int columnaGrupo) {
  final variable = datos.variables[columna];
  final variableGrupo = datos.variables[columnaGrupo];
  final titulo = '${variable.nombreVisible} según ${variableGrupo.nombreVisible}';

  final grupos = valoresPorGrupo(datos, columna, columnaGrupo);
  if (grupos.length < 2) {
    return Resultado(
      titulo: titulo,
      tablas: [],
      advertencias: ['La variable de grupos debe tener al menos 2 categorías.'],
    );
  }

  // Paso 1: una fila por grupo.
  final filas = <List<String>>[];
  final cajas = <ResumenCaja>[];
  String? grupoMasHomogeneo;
  String? grupoMenosHomogeneo;
  var menorCv = double.infinity;
  var mayorCv = -1.0;
  var gruposChicos = 0;

  for (final grupo in categoriasOrdenadas(grupos.keys)) {
    final valores = grupos[grupo]!;
    final etiqueta = variableGrupo.textoDeValor(grupo);

    if (valores.length < 2) {
      gruposChicos++;
      continue;
    }

    final media = calcularMedia(valores);
    final desviacion = calcularDesviacion(valores);
    final cv = desviacion / media * 100;

    filas.add([
      etiqueta,
      '${valores.length}',
      formatear(media),
      formatear(calcularMediana(valores)),
      formatear(desviacion),
      formatear(calcularVarianza(valores)),
      media > 0 ? '${formatear(cv, decimales: 2)} %' : '—',
      formatearValor(calcularMinimo(valores)),
      formatearValor(calcularMaximo(valores)),
    ]);
    cajas.add(calcularCaja(etiqueta, valores));

    if (media > 0 && cv < menorCv) {
      menorCv = cv;
      grupoMasHomogeneo = etiqueta;
    }
    if (media > 0 && cv > mayorCv) {
      mayorCv = cv;
      grupoMenosHomogeneo = etiqueta;
    }
  }

  final tabla = TablaResultado(
    titulo: 'Descriptivos por grupo',
    encabezados: ['Grupo', 'N', 'Media', 'Mediana', 'Desv. estándar', 'Varianza', 'CV', 'Mínimo', 'Máximo'],
    filas: filas,
  );

  final advertencias = <String>[
    if (gruposChicos > 0) 'Se omitieron $gruposChicos grupo(s) con menos de 2 casos.',
    'El CV solo tiene sentido si la variable no toma valores negativos (ej: edades, tiempos, notas).',
  ];

  var interpretacion = '';
  if (grupoMasHomogeneo != null && grupoMenosHomogeneo != null) {
    interpretacion =
        'Según el coeficiente de variación, "$grupoMasHomogeneo" es el grupo más homogéneo '
        '(CV = ${formatear(menorCv, decimales: 1)} %) y "$grupoMenosHomogeneo" el más disperso '
        '(CV = ${formatear(mayorCv, decimales: 1)} %). ${describirCoeficienteDeVariacion(mayorCv)}';
  }

  return Resultado(
    titulo: titulo,
    tablas: [tabla],
    pasos: [
      PasoSolucion(
        titulo: 'Coeficiente de variación',
        formula: 'CV = s / x̄ · 100 %',
        sustitucion: 'Se calcula en cada grupo con su propia media y desviación',
        valor: 'El menor CV indica el grupo más homogéneo',
        explicacion: 'El CV no tiene unidades, por eso sirve para comparar la dispersión '
            'de grupos con medias distintas (la desviación sola no basta).',
      ),
    ],
    advertencias: advertencias,
    interpretacion: interpretacion,
    grafica: DatosGrafica(
      tipo: TipoGrafica.caja,
      titulo: '${variable.nombreVisible} por ${variableGrupo.nombreVisible}',
      tituloEjeX: variableGrupo.nombreVisible,
      tituloEjeY: variable.nombreVisible,
      cajas: cajas,
    ),
  );
}
