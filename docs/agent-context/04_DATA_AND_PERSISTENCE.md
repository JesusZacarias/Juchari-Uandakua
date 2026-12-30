# Datos y persistencia

SQLite juchari_uandakua.db, esquema versión 3 (lib/core/database/schema.dart):
- regions: id, name, position.
- communities: id (clave INEGI), name, municipality, region_id, latitude, longitude.
- sources: id, type, title, author, publisher, edition, url, rights_status.
- categories: id, name_es, name_pur, description.
- concepts: id, meaning_es, search_es, category_id, note.
- words (formas): id, concept_id, word_pur, search_pur, phonetic, origin (purepecha,
  prestamo o null), create_at.
- testimonies: id, word_id, community_id (puede ser null), audio_asset, source_id,
  source_page, review_status.
- examples, favorites: sin cambios. articles, article_sources: vacías.

search_es y search_pur son copias sin acentos ni apóstrofos, solo para buscar.
La grafía original nunca cambia. La ñ se conserva como letra distinta.
La migración 1 a 2 crea un significado por palabra y conserva favoritos y
ejemplos. La 2 a 3 pasa comunidad, voz, fuente y revisión de cada palabra a un
testimonio, con los mismos identificadores. No hay ruta para volver a la versión 1.

El catálogo rechaza entradas en_duda. Los permisos de cada aporte se llevan en
la hoja de captura; antes de empaquetar se incluyen solo los que lo permiten.

Atención: words usa create_at, no created_at. Las fechas se serializan como
texto ISO 8601 UTC.

Se activan claves foráneas al abrir. El catálogo se valida antes de importar;
categorías, palabras y ejemplos se escriben en una transacción. Se actualizan
IDs existentes y se insertan nuevos. Solo se borran, con su favorito, las palabras de
retired_words. Los testimonios de cada palabra del catálogo se reemplazan completos.
El catálogo empaquetado se reaplica idempotentemente al arrancar. Su versión
es independiente del esquema: no se usa aún una tabla de control de contenido.
Esto es suficiente para diez entradas; antes de un catálogo grande se medirá
el coste y se diseñará el registro persistente de versiones con migración.

Fuentes y páginas se guardan en la base; la pantalla de Créditos todavía las lee
del JSON assets/content/catalog.json. No editar contenido de producción desde
la interfaz en el MVP. La futura importación externa requiere selección de
archivo, vista previa y validación; no está implementada por tener un JSON.
