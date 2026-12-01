// Prueba rápida de la interfaz: la app abre, carga datos, ejecuta un análisis
// y muestra el resultado con su solución paso a paso.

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
    // Simulamos que ya hay una clave guardada para que no salga el diálogo.
    FlutterSecureStorage.setMockInitialValues({'gemini_clave_api': 'clave-de-prueba'});
  });

  testWidgets('cargar datos, analizar y ver el resultado', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const UcalApp());
    await tester.pumpAndSettle();
    expect(find.text('Primeros pasos'), findsOneWidget);

    final contexto = tester.element(find.byType(Scaffold).first);
    final proyecto = contexto.read<EstadoProyecto>();
    proyecto.reemplazarDatos(importarCsv('nota\n12\n15\n14\n18\n11\n').datos, 'prueba.csv');

    proyecto.ejecutar('descriptivos', [0]);
    contexto.read<EstadoNavegacion>().irA(Pagina.resultados);
    await tester.pumpAndSettle();

    expect(find.text('Descriptivos: nota'), findsOneWidget);
    expect(find.text('Ver solución paso a paso'), findsOneWidget);
  });

  testWidgets('en celular el menú lateral se vuelve deslizable', (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const UcalApp());
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.menu), findsOneWidget);
  });
}
