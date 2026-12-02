// Qué pantalla se está mostrando y si el panel del asistente está abierto.

import 'package:material_ui/material_ui.dart';

enum Pagina { inicio, datos, variables, analisis, graficas, probabilidad, resultados, ajustes }

class EstadoNavegacion extends ChangeNotifier {
  Pagina paginaActual = Pagina.inicio;
  bool asistenteAbierto = false;

  void irA(Pagina pagina) {
    paginaActual = pagina;
    notifyListeners();
  }

  void abrirAsistente() {
    asistenteAbierto = true;
    notifyListeners();
  }

  void cerrarAsistente() {
    asistenteAbierto = false;
    notifyListeners();
  }

  void alternarAsistente() {
    asistenteAbierto = !asistenteAbierto;
    notifyListeners();
  }
}
