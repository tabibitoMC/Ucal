// La app: registra los estados compartidos y aplica el tema.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'estado/estado_asistente.dart';
import 'estado/estado_guia.dart';
import 'estado/estado_navegacion.dart';
import 'estado/estado_proyecto.dart';
import 'pantallas/estructura_principal.dart';
import 'tema/tema_ucal.dart';

class UcalApp extends StatelessWidget {
  const UcalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => EstadoProyecto()),
        ChangeNotifierProvider(create: (_) => EstadoNavegacion()),
        ChangeNotifierProvider(create: (_) => EstadoAsistente()),
        ChangeNotifierProvider(create: (_) => EstadoGuia()),
      ],
      child: MaterialApp(
        title: 'Ucal',
        debugShowCheckedModeBanner: false,
        theme: crearTemaUcal(),
        home: const EstructuraPrincipal(),
      ),
    );
  }
}
