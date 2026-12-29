# Incremento 003 — Base v2, búsqueda tolerante y mapa

## Propósito
Comparar cómo se dice lo mismo en cada comunidad y encontrar palabras aunque se
escriban sin acentos.

## Qué cambia
- Un significado puede tener muchas palabras, cada una con su comunidad.
- arbol encuentra árbol y ajusi encuentra ajusï; la grafía guardada no cambia.
- Mapa de voces en Inicio y "Ver en el mapa" en cada palabra.
- Se retiran las tarjetas Aprender y Progreso (D025).
- Transiciones: cada pantalla lleva su fondo opaco (PageFrame). Antes eran
  transparentes y la anterior se veía detrás. Las secciones de la barra cambian
  sin animación y el contorno del mapa se interpreta fuera del hilo de interfaz.
- El detalle muestra la comunidad o "sin registrar".

## Orden de estudio
1. lib/core/database/schema.dart: tablas y migración.
2. lib/core/text/search_text.dart: copia para buscar.
3. lib/core/database/seed_catalog.dart y seed_importer.dart: validación y carga.
4. lib/features/dictionary/data/data_sources/word_query.dart: consulta común.
5. lib/features/map/domain, data y presentation, en ese orden.
6. test/core/database/migration_test.dart y test/features/map.

## Evidencia
- flutter test: 50 aprobadas, incluida la migración desde una base v1 real.
- flutter analyze: sin errores; 30 avisos, todos por package:flutter/material.dart.
- iPhone 17 virtual (iOS 27.3): integration_test/mvp_flow_test.dart aprobó, con el
  mapa. Al instalar sobre la versión anterior, la base pasó de v1 a v2 y conservó
  el favorito guardado.
- Android: APK debug arm64 compilado, sin ejecutar.
- Capturas revisadas: docs/evidence/v2-ios.

## Límites
- Nurio es la única comunidad y aún no tiene palabras. Las diez de Lathrop no
  indican comunidad: no se atribuyen a ninguna y no aparecen en el mapa.
- Sin reproducción de audio, textos culturales ni contacto para colaborar.
- La v2 abrió en un iPhone físico; la corrección de transiciones aún no se ha
  confirmado ahí. Sin ejecutar en Android.
- Los contornos están simplificados a unos 650 m; no son límites oficiales.
