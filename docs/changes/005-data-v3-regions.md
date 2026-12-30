# Incremento 005 — Base v3 y vista por región

## Propósito
Guardar por separado el significado, cada forma de decirlo y quién la respalda, para no
repetir palabras cuando dos pueblos las dicen igual.

## Qué cambia
- Esquema v3: `concepts` (significado), `words` (forma) y `testimonies` (pueblo, voz o
  libro). `regions` tiene las cuatro regiones. Los identificadores de las palabras no
  cambian, así que los favoritos se conservan.
- Mapa: se elige una región en la lista o en un punto. Cada palabra nombra el pueblo:
  "Sierra o Meseta · Voz de Nurio".
- Detalle: "Dónde se dice así", "También se dice" y aviso de palabra adaptada del español.
- Santa Cruz Tanaco se agrega como comunidad, todavía sin palabras.
- Convertidor: cada fila es el testimonio de una persona.

## Reglas del convertidor
- Misma escritura y significado: se suma a la forma. Una escritura que solo cambia en
  acentos se detiene hasta que alguien decida (`distinct_form = si`).
- Confirma otra persona de la misma comunidad (`reviewer_code` y `reviewer_community`) o
  un libro registrado (`confirm_source`, `confirm_page`).
- Corregir la escritura de un testimonio único conserva la palabra. Si otra persona la
  respalda, la corrección crea o usa otra forma.
- Retirar un permiso quita solo ese testimonio. La palabra sale cuando no le queda ninguno.
- `word_es` se busca en significados-base.csv, que también da el tema.
- Privacidad y audio: iguales que en 004-audio-importer.md.

## Orden de estudio
1. docs/ESTRUCTURA_DESARROLLO.md: las tres piezas.
2. lib/core/database/schema.dart, seed_catalog.dart y seed_importer.dart.
3. lib/features/dictionary/domain/entities/word.dart y data_sources/word_query.dart.
4. lib/features/map: domain y presentation.
5. tool/src/word_importer.dart y test/tool/word_importer_test.dart.

## Evidencia (2026-12-30)
- flutter test: 67 aprobadas, con migraciones desde v1 y v2. flutter analyze: sin errores;
  solo los avisos conocidos de package:flutter/material.dart.
- iPhone 17 virtual: al instalar sobre la v2, la base pasó a v3 y conservó el favorito.
- Con datos sintéticos en una copia temporal, dos pueblos con la misma palabra dieron una
  forma; con palabras distintas, dos. El audio sonó hasta el final y el recorrido aprobó.
- El APK debug arm64 compila.

## Límites
- Sin palabras reales de Nurio ni de Tanaco.
- Sin probar en teléfonos físicos ni en Android en ejecución.
- Expresiones y aclaraciones todavía no tienen una pantalla propia.
- Las categorías de Lathrop conviven con los temas nuevos hasta retirar esas palabras.
