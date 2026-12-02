// Prueba de "usuario real": recorre la app tocando botones y escribiendo,
// igual que lo haría una persona. Si algún botón no hiciera nada de verdad,
// esta prueba falla.
//
// Flujo: crear variables -> escribir datos (con Enter y tocando otra celda)
// -> borrar una fila -> ejecutar Descriptivos y ANOVA -> copiar el resultado.

import 'package:backend/backend.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:ucal/src/app.dart';
import 'package:ucal/src/estado/estado_proyecto.dart';

void main() {
  setUp(() {
    // Clave guardada y tutoriales ya vistos, para que no salgan ventanas.
    FlutterSecureStorage.setMockInitialValues({
      'gemini_clave_api': 'clave-de-prueba',
      'tutoriales_vistos': 'inicio,datos,variables,analisis,graficas,probabilidad,resultados,ajustes',
    });
  });

  Future<void> abrirApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const UcalApp());
    await tester.pumpAndSettle();
  }

  EstadoProyecto proyectoDe(WidgetTester tester) {
    return tester.element(find.byType(Scaffold).first).read<EstadoProyecto>();
  }

  Future<void> crearVariable(WidgetTester tester, String nombre, {bool nominal = false}) async {
    await tester.enterText(find.widgetWithText(TextField, 'Nombre'), nombre);
    if (nominal) {
      await tester.tap(find.textContaining('Nominal —'));
      await tester.pump();
    }
    await tester.tap(find.text('Crear variable'));
    await tester.pumpAndSettle();
  }

  /// Toca una celda y escribe en ella.
  Future<void> escribirEnCelda(WidgetTester tester, Finder celda, String texto, {bool conEnter = true}) async {
    await tester.tap(celda);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, texto);
    if (conEnter) {
      await tester.testTextInput.receiveAction(TextInputAction.done);
    }
    await tester.pumpAndSettle();
  }

  Future<void> elegirEnDesplegable(WidgetTester tester, String etiqueta, String opcion) async {
    await tester.tap(find.widgetWithText(DropdownButtonFormField<int>, etiqueta));
    await tester.pumpAndSettle();
    await tester.tap(find.text(opcion).last);
    await tester.pumpAndSettle();
  }

  testWidgets('crear datos a mano, analizarlos y copiar el resultado', (tester) async {
    await abrirApp(tester);
    final proyecto = proyectoDe(tester);

    // 1. Ir a la Vista de datos desde el menú lateral.
    await tester.tap(find.text('Vista de datos'));
    await tester.pumpAndSettle();
    expect(find.text('Tu tabla está vacía'), findsOneWidget);

    // 2. "Escribir a mano" abre el diálogo de nueva variable.
    await tester.tap(find.text('Escribir a mano'));
    await tester.pumpAndSettle();
    await crearVariable(tester, 'nota final'); // con espacio: debe quedar nota_final
    expect(proyecto.datos.variables.first.nombre, 'nota_final');

    await tester.tap(find.text('Nueva variable'));
    await tester.pumpAndSettle();
    await crearVariable(tester, 'turno', nominal: true);
    expect(proyecto.datos.cantidadDeVariables, 2);
    expect(proyecto.datos.variables[1].nivel, NivelMedida.nominal);

    // 3. Escribir datos. La primera columna con Enter (baja sola de fila).
    final notas = ['15', '12', '17', '14', '11', '18', '13', '16', '9'];
    final turnos = ['1', '2', '3', '1', '2', '3', '1', '2', '3'];

    // La primera celda se toca; después Enter va bajando solo.
    await tester.tap(find.byKey(const ValueKey('celda-0-0')));
    await tester.pumpAndSettle();
    for (final nota in notas) {
      await tester.enterText(find.byType(TextField).last, nota);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }
    expect(proyecto.datos.columnaComoNumeros(0), [15, 12, 17, 14, 11, 18, 13, 16, 9]);

    // 4. La segunda columna SIN Enter: se toca la celda de abajo y lo escrito
    //    debe guardarse igual (antes se perdía).
    for (var fila = 0; fila < turnos.length; fila++) {
      await escribirEnCelda(
        tester,
        find.byKey(ValueKey('celda-$fila-1')),
        turnos[fila],
        conEnter: false,
      );
    }
    // La última se cierra tocando otra celda y luego Escape (que no cambia nada).
    await tester.tap(find.byKey(const ValueKey('celda-0-0')));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(proyecto.datos.columnaComoTexto(1), turnos);
    expect(proyecto.hayCambiosSinGuardar, isTrue);
    expect(find.text('• sin guardar'), findsOneWidget);

    // 5. Borrar una fila desde el menú del número de fila.
    proyecto.agregarFila(); // fila 10 vacía, para borrarla
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Opciones de la fila 10'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar esta fila'));
    await tester.pumpAndSettle();
    expect(proyecto.datos.cantidadDeFilas, 9);

    // 6. Descriptivos desde la pantalla Estadísticas.
    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descriptivos'));
    await tester.pumpAndSettle();
    await elegirEnDesplegable(tester, 'Variable', 'nota_final');
    await tester.tap(find.text('Ejecutar'));
    await tester.pumpAndSettle();

    expect(find.text('Descriptivos: nota_final'), findsOneWidget);
    expect(find.text('13.889'), findsWidgets); // media de las 9 notas = 125 / 9

    // 7. ANOVA con los 3 turnos.
    await tester.tap(find.text('Estadísticas'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ANOVA de un factor'));
    await tester.pumpAndSettle();
    await elegirEnDesplegable(tester, 'Variable dependiente', 'nota_final');
    await elegirEnDesplegable(tester, 'Factor (grupos)', 'turno');
    await tester.tap(find.text('Ejecutar'));
    await tester.pumpAndSettle();
    expect(find.text('ANOVA: nota_final según turno'), findsOneWidget);
    expect(proyecto.resultados.length, 2);

    // 8. Copiar el resultado al portapapeles.
    String? copiado;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (llamada) async {
      if (llamada.method == 'Clipboard.setData') {
        copiado = (llamada.arguments as Map)['text'] as String;
      }
      return null;
    });
    await tester.tap(find.byTooltip('Copiar tablas (para pegar en Excel o Word)').first);
    await tester.pumpAndSettle();
    expect(copiado, contains('Entre grupos\t'));
  });

  testWidgets('el menú Archivo existe y tiene sus opciones', (tester) async {
    await abrirApp(tester);

    await tester.tap(find.byTooltip('Archivo: guardar, abrir, importar, exportar'));
    await tester.pumpAndSettle();

    for (final opcion in ['Nuevo proyecto', 'Abrir proyecto…', 'Guardar proyecto…', 'Importar Excel/CSV…', 'Exportar datos a CSV']) {
      expect(find.text(opcion), findsOneWidget, reason: opcion);
    }
  });
}
