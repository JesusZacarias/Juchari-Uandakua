# Incremento 004 — Voces y convertidor de palabras

## Propósito
Que una grabación hecha con el teléfono llegue a la app con permiso, revisión y sin
datos personales, y que se pueda escuchar sin internet.

## Qué cambia
- Botón para escuchar en las listas, el mapa y el detalle. Solo aparece si hay voz.
  Suena una a la vez y baja el volumen de otra música.
- Dependencia nueva: audioplayers 6.8 (licencia MIT, Android e iOS).
- `tool/import_words.dart` pasa la hoja CSV y sus audios al catálogo.
- El catálogo puede declarar `retired_words`: la app quita esas palabras, con su
  favorito, de los teléfonos que ya las tenían. No borra ninguna otra.
- El detalle distingue lo revisado de lo pendiente. El esquema SQLite no cambia.

## Reglas del convertidor
- Entra solo lo que tiene permission_app = si, review_status = revisada y un
  reviewer_code distinto de quien habla. Lo demás se informa por fila.
- Si una palabra publicada pierde el permiso o queda en duda, se retira. Que falte
  un audio en este equipo o una fila en la hoja no retira nada.
- speaker_code debe ser un código (H01): un nombre real se rechaza.
- Borra título, ubicación y comentarios incrustados en el audio. Notas, contactos y
  permisos no pasan al catálogo.
- Rechaza audio renombrado, de más de 2 MB o sin pérdida (ALAC).

## Orden de estudio
1. tool/import_words.dart y tool/src/word_importer.dart.
2. tool/src/audio_file.dart y tool/src/csv.dart.
3. lib/features/audio: domain, data y presentation.
4. lib/core/database/seed_importer.dart: palabras retiradas.
5. test/tool/word_importer_test.dart y test/features/audio.

## Evidencia (2026-12-30)
- flutter test: 62 aprobadas. flutter analyze: sin errores; solo los avisos
  conocidos por package:flutter/material.dart.
- iPhone 17 virtual: con un tono sintético, en una copia temporal, el convertidor lo
  agregó, integration_test/audio_test.dart lo reprodujo hasta el final y Nurio se
  marcó en el mapa. Al quitar el permiso, la palabra salió de la base instalada.
- También aprobó integration_test/mvp_flow_test.dart.
- Compilan el APK debug arm64 y la versión profile de iOS.

## Límites
- Todavía no hay ninguna voz real en la app.
- Sin probar en teléfonos físicos ni en Android en ejecución.
- El convertidor no juzga pronunciación, ruido ni escritura.
- Retirar una palabra la quita de las versiones siguientes, no del historial de Git.
