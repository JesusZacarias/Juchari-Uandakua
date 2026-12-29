# Datos y persistencia

SQLite juchari_uandakua.db, esquema versión 1:
- categories: id, name_es, name_pur, description.
- words: id, word_pur, word_es, phonetic, category_id, create_at.
- examples: id, word_id, example_pur, example_es.
- favorites: word_id, created_at.

Migración aprobada en rumbo, sin diseñar ni implementar: región, comunidad,
fuente, revisión, permisos y audio por entrada. El diseño concreto se presenta
para aprobación antes de cambiar el esquema.

Atención: words usa create_at, no created_at. Las fechas se serializan como
texto ISO 8601 UTC. No se cambia el esquema en este incremento.

Se activan claves foráneas al abrir. El catálogo se valida antes de importar;
categorías, palabras y ejemplos se escriben en una transacción. Se actualizan
IDs existentes y se insertan nuevos; no se borran filas ni favoritos.
El catálogo empaquetado se reaplica idempotentemente al arrancar. Su versión
es independiente del esquema: no se usa aún una tabla de control de contenido.
Esto es suficiente para diez entradas; antes de un catálogo grande se medirá
el coste y se diseñará el registro persistente de versiones con migración.

Fuentes y páginas se conservan en JSON vinculado por ID de palabra; todavía no
hay tablas nuevas para procedencia. No editar contenido de producción desde
la interfaz en el MVP. La futura importación externa requiere selección de
archivo, vista previa y validación; no está implementada por tener un JSON.
