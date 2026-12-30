# Diseño de datos v2

SUSTITUIDO por el esquema v3 (changes/005-data-v3-regions.md). Se conserva como historia.

Estado: aprobado e implementado el 2026-12-29. Las tablas articles y
article_sources existen, pero todavía no tienen contenido ni pantalla.

## Idea
Hoy una fila mezcla la palabra con su significado. Para comparar pueblos en el
mapa hay que separarlos: un **significado** ("agua") tiene muchas **palabras**,
una o más por comunidad.

## Tablas
| Tabla | Contenido |
|---|---|
| communities | clave INEGI, nombre, municipio, región, latitud, longitud |
| sources | tipo, título, autor, editorial, año, URL, situación de derechos |
| concepts | significado en español, categoría, nota |
| words | significado, comunidad (puede faltar), escritura, pronunciación, audio, fuente, página, revisión |
| articles | título, texto propio, tema |
| article_sources | texto, fuente, página |
| categories, examples, favorites | se conservan |

Primera comunidad: 160650006, Nurio, Paracho, 19.6553814, -102.1304669.
Fuente: INEGI, catálogo del Marco Geoestadístico y Censo 2020.

## Reglas
- Una palabra tomada de un libro sin comunidad conocida la deja vacía y no
  aparece en el mapa.
- La app solo incluye entradas revisadas y con permiso para la app.
- Contactos y consentimientos nunca entran en la app ni en su base.
- La escritura original no cambia; para buscar se usa una copia sin acentos.

## Migración
Versión 1 a 2 conservando los favoritos. Cada palabra actual genera su
significado. Se prueba con una base v1 real antes de aceptarla.

## Mapa
Dibujo propio con contornos municipales de INEGI simplificados y un punto por
comunidad. Sin conexión ni servicio externo de mapas. Crédito visible a INEGI.
Se amplía conforme lleguen voces; no se dibujan fronteras de variantes.
