// Elegir un archivo del dispositivo y prepararlo, ya sea para importarlo
// directamente o para dárselo a Gemini.

import 'dart:convert';

import 'package:backend/backend.dart';
import 'package:file_picker/file_picker.dart';

class ArchivoElegido {
  final String nombre;
  final String extension;
  final List<int> bytes;

  ArchivoElegido(this.nombre, this.extension, this.bytes);
}

const extensionesDeDatos = ['csv', 'xlsx'];
const extensionesParaIA = ['csv', 'xlsx', 'pdf', 'png', 'jpg', 'jpeg'];

/// Abre el selector de archivos. Devuelve null si el usuario cancela.
Future<ArchivoElegido?> elegirArchivo(List<String> extensiones) async {
  final archivo = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: extensiones,
  );

  if (archivo == null) {
    return null;
  }

  final bytes = await archivo.readAsBytes();
  final extension = archivo.name.split('.').last.toLowerCase();
  return ArchivoElegido(archivo.name, extension, bytes);
}

/// Igual que [elegirArchivo] pero sin filtro de extensión.
Future<ArchivoElegido?> elegirCualquierArchivo() async {
  final archivo = await FilePicker.pickFile(type: FileType.any);
  if (archivo == null) {
    return null;
  }

  final bytes = await archivo.readAsBytes();
  final extension = archivo.name.split('.').last.toLowerCase();
  return ArchivoElegido(archivo.name, extension, bytes);
}

/// Importación directa, sin IA. Devuelve los datos y avisos de lo que se hizo
/// (filas de título saltadas, columnas vacías quitadas, etc.).
/// [hoja] solo aplica a Excel: qué hoja importar (null = la primera con datos).
ResultadoImportacion importarSinIA(ArchivoElegido archivo, {String? hoja}) {
  if (archivo.extension == 'xlsx') {
    return importarExcel(archivo.bytes, hoja: hoja);
  }
  return importarCsv(decodificarTexto(archivo.bytes));
}

/// Prepara el archivo en el formato que entiende Gemini.
ArchivoParaIA prepararParaIA(ArchivoElegido archivo) {
  switch (archivo.extension) {
    case 'csv':
      return ArchivoParaIA.comoTexto(
        nombre: archivo.nombre,
        texto: decodificarTexto(archivo.bytes),
      );
    case 'xlsx':
      return ArchivoParaIA.comoTexto(
        nombre: archivo.nombre,
        texto: excelComoTextoParaIA(archivo.bytes),
      );
    case 'pdf':
      return ArchivoParaIA.comoBytes(
        nombre: archivo.nombre,
        bytes: archivo.bytes,
        tipoMime: 'application/pdf',
      );
    case 'png':
      return ArchivoParaIA.comoBytes(nombre: archivo.nombre, bytes: archivo.bytes, tipoMime: 'image/png');
    default:
      return ArchivoParaIA.comoBytes(nombre: archivo.nombre, bytes: archivo.bytes, tipoMime: 'image/jpeg');
  }
}

/// Excel en español suele guardar los CSV en Latin-1 (no UTF-8).
/// Probamos UTF-8 y, si falla, usamos Latin-1 para que las tildes salgan bien.
String decodificarTexto(List<int> bytes) {
  String texto;
  try {
    texto = utf8.decode(bytes);
  } on FormatException {
    texto = latin1.decode(bytes);
  }

  // Quitamos la marca BOM que pone Excel al inicio de algunos archivos.
  if (texto.startsWith('﻿')) {
    texto = texto.substring(1);
  }
  return texto;
}
