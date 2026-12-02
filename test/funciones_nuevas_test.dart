// Prueba de "usuario real" para las funciones nuevas: calculadora binomial,
// Calcular variable y Agrupar en rangos, tocando los botones como una persona.

import 'package:backend/backend.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:ucal/src/app.dart';
import 'package:ucal/src/estado/estado_navegacion.dart';
import 'package:ucal/src/estado/estado_proyecto.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'gemini_clave_api': 'clave-de-prueba',
      'tutoriales_vistos': 'inicio,datos,variables,analisis,graficas,probabilidad,resultados,ajustes',
    });
  });

  Future<BuildContext> abrirApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const UcalApp());
    await tester.pumpAndSettle();
    return tester.element(find.byType(Scaffold).first);
  }

  /// Una tabla chica con dos notas por alumno.
  Dataset notas() {
    final datos = Dataset();
    datos.agregarVariable(Variable(nombre: 'p1'));
    datos.agregarVariable(Variable(nombre: 'p2'));
    datos.filas.addAll([
      ['12', '16'],
      ['8', '10'],
      ['15', '19'],
    ]);
    return datos;
  }

  testWidgets('la calculadora binomial resuelve el ejemplo y lo guarda en Resultados', (tester) async {
    final contexto = await abrirApp(tester);
    await tester.tap(find.text('Probabilidad').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calcular'));
    await tester.pumpAndSettle();

    final proyecto = contexto.read<EstadoProyecto>();
    expect(proyecto.resultados, hasLength(1));
    expect(proyecto.resultados.first.tablas[0].filas[0][1], '0.0746');
    expect(find.textContaining('P(X = 2) en una Binomial'), findsOneWidget);
  });

  testWidgets('Calcular variable crea el promedio', (tester) async {
    final contexto = await abrirApp(tester);
    final proyecto = contexto.read<EstadoProyecto>();
    proyecto.reemplazarDatos(notas(), 'notas.xlsx');
    contexto.read<EstadoNavegacion>().irA(Pagina.datos);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calcular variable'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nombre de la variable nueva'), 'promedio');
    await tester.enterText(find.widgetWithText(TextField, 'Fórmula'), '(p1 + p2) / 2');
    await tester.pumpAndSettle();
    expect(find.textContaining('fila 1: 14'), findsOneWidget); // vista previa

    await tester.tap(find.text('Crear variable'));
    await tester.pumpAndSettle();

    final columna = proyecto.datos.indiceDeVariable('promedio');
    expect(columna, 2);
    expect(proyecto.datos.columnaComoNumeros(columna), [14, 9, 17]);
  });

  testWidgets('una fórmula mal escrita muestra el error y no crea nada', (tester) async {
    final contexto = await abrirApp(tester);
    final proyecto = contexto.read<EstadoProyecto>();
    proyecto.reemplazarDatos(notas(), 'notas.xlsx');
    contexto.read<EstadoNavegacion>().irA(Pagina.datos);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calcular variable'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nombre de la variable nueva'), 'mal');
    await tester.enterText(find.widgetWithText(TextField, 'Fórmula'), 'p1 + p3');
    await tester.pumpAndSettle();
    expect(find.textContaining('No existe la variable "p3"'), findsOneWidget);

    await tester.tap(find.text('Crear variable'));
    await tester.pumpAndSettle();
    expect(proyecto.datos.cantidadDeVariables, 2);
  });

  testWidgets('Agrupar en rangos propone rangos y crea la variable con etiquetas', (tester) async {
    final contexto = await abrirApp(tester);
    final proyecto = contexto.read<EstadoProyecto>();
    proyecto.reemplazarDatos(notas(), 'notas.xlsx');
    contexto.read<EstadoNavegacion>().irA(Pagina.datos);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agrupar en rangos'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(DropdownButtonFormField<int>, 'Variable a agrupar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('p1').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Crear variable'));
    await tester.pumpAndSettle();

    final columna = proyecto.datos.indiceDeVariable('p1_grupos');
    expect(columna, 2);
    final variable = proyecto.datos.variables[columna];
    expect(variable.nivel, NivelMedida.ordinal);
    expect(variable.etiquetasDeValor, isNotEmpty);
    expect(proyecto.datos.columnaComoTexto(columna), hasLength(3)); // las 3 filas tienen grupo
  });
}
