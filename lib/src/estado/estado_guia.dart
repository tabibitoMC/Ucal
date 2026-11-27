// Recuerda qué tutoriales ya vio el usuario, para no mostrarlos cada vez.
// Se guarda en el almacenamiento del dispositivo (igual que la clave).

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

import 'estado_navegacion.dart';

class EstadoGuia extends ChangeNotifier {
  static const _almacen = FlutterSecureStorage();
  static const _llave = 'tutoriales_vistos';

  final Set<Pagina> _vistas = {};
  bool cargado = false;

  bool yaVio(Pagina pagina) {
    return _vistas.contains(pagina);
  }

  Future<void> cargar() async {
    // Se guarda como texto: "inicio,datos,variables"
    final texto = await _almacen.read(key: _llave) ?? '';

    for (final nombre in texto.split(',')) {
      for (final pagina in Pagina.values) {
        if (pagina.name == nombre) {
          _vistas.add(pagina);
        }
      }
    }

    cargado = true;
    notifyListeners();
  }

  Future<void> marcarVista(Pagina pagina) async {
    _vistas.add(pagina);
    notifyListeners();
    await _guardar();
  }

  /// Para el botón de Ajustes "Volver a ver los tutoriales".
  Future<void> reiniciar() async {
    _vistas.clear();
    notifyListeners();
    await _guardar();
  }

  Future<void> _guardar() async {
    final nombres = <String>[];
    for (final pagina in _vistas) {
      nombres.add(pagina.name);
    }
    await _almacen.write(key: _llave, value: nombres.join(','));
  }
}
