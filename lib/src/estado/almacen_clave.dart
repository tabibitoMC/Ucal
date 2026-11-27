// Guarda la clave de Gemini y los ajustes en el almacenamiento seguro del sistema:
//   - Windows: cifrado con la cuenta del usuario (DPAPI)
//   - Android: Keystore
// La clave nunca se escribe en un archivo del proyecto ni sube al repositorio.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AlmacenClave {
  static const _almacen = FlutterSecureStorage();

  static const _llaveClave = 'gemini_clave_api';
  static const _llaveModelo = 'gemini_modelo';

  static Future<String?> leerClave() {
    return _almacen.read(key: _llaveClave);
  }

  static Future<void> guardarClave(String clave) {
    return _almacen.write(key: _llaveClave, value: clave.trim());
  }

  static Future<void> borrarClave() {
    return _almacen.delete(key: _llaveClave);
  }

  static Future<String?> leerModelo() {
    return _almacen.read(key: _llaveModelo);
  }

  static Future<void> guardarModelo(String modelo) {
    return _almacen.write(key: _llaveModelo, value: modelo);
  }
}
