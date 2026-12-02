# Instrucciones para asistentes de IA que trabajen en este repo

- Lee y sigue `ESTILO.md` antes de escribir código. El código debe ser fácil de explicar a un
  estudiante: funciones cortas, bucles `for` normales, nombres en español, comentarios del "para qué".
- `backend/` (Dart puro) = lógica. `lib/src/` (Flutter) = interfaz. No mezclar.
- Gemini nunca calcula estadísticas; solo llena datos, aconseja, revisa y conversa.
- Todo análisis nuevo: un archivo en `backend/lib/estadistica/`, registrarlo en `catalogo.dart`,
  y un test en `backend/test/` comparado contra scipy/R/SPSS.
- Toda gráfica nueva: datos en `backend/lib/graficas/`, registro en `catalogo_graficas.dart`;
  el dibujo en `lib/src/componentes/graficas/` y su caso en `grafica_resultado.dart`.
- Calculadoras que no usan la tabla (probabilidad, conteo): `backend/lib/probabilidad/`, con test
  contra scipy. Transformaciones de columnas: `backend/lib/transformar/`. El informe de Word se
  arma en `backend/lib/proyecto/informe_word.dart`; la interfaz solo dibuja las gráficas a PNG.
- Los textos de ayuda (descripción de pantalla, tutoriales, explicaciones de tipo/nivel) van en
  `lib/src/guia/textos_guia.dart`. Toda pantalla nueva necesita su `GuiaPantalla` ahí.
- Nunca escribir la clave de Gemini en el código ni en archivos del repo.
- Antes de terminar: `flutter analyze`, `flutter test` y `cd backend && dart test`.
