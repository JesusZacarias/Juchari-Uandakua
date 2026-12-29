# Visión: plataforma de datos abierta del P’urhépecha

Estado: PLAN, no implementado. Acordado como dirección el 2026-12-14.
No construir nada de esto sin un incremento aprobado.
Desde el 2026-12-29 el orden de trabajo es el de 08_ROADMAP.md; las fases de
este documento son referencia. El acervo inicial no usa servidor (D022).

## Propósito
Reunir vocabulario P’urhépecha por variante y región, con procedencia, y
compartirlo con personas, academia, gobierno y empresas: gratis o con un
ingreso que solo busque sostener la infraestructura. No se busca lucrar con
la lengua ni con la cultura. La app es el primer cliente y la principal
vía de captura de la plataforma.

## Separación
- App Juchári Uandákua (este repositorio): aprender, consultar offline y,
  en una fase futura, aportar con consentimiento.
- Plataforma de corpus (repositorio propio, nombre técnico propuesto
  juchari-corpus): esquema, revisión, procedencia, exportaciones y API.
- Panel de revisión (web): más adelante, para hablantes y revisores.

El contrato entre ambos es el formato de exportación del corpus y, después,
la API. El catálogo empaquetado de la app debe evolucionar hasta ser una
exportación de la plataforma; así la app es cliente desde el primer día.

## Compartir con bajo costo
1. Exportaciones versionadas (JSON/CSV/SQLite) publicadas como archivos:
   la forma más barata y duradera de compartir una base completa.
2. API de lectura solo para consultas en vivo, con límites de uso.
3. API de escritura solo para aportes autenticados o anónimos moderados.

## Infraestructura y salida
Proveedor candidato: Supabase (servicio de pago: requiere autorización).
Se usan solo piezas estándar para poder migrar sin reescribir:
PostgreSQL, migraciones en SQL plano, Row Level Security de PostgreSQL,
PostgREST para lectura y almacenamiento compatible con S3 para audio.
Plan de salida: pg_dump + copia del almacenamiento hacia otro PostgreSQL
administrado o autoalojado. La lógica de negocio no vive en funciones
propietarias del proveedor.

## Datos mínimos de cada elemento del corpus
Procedencia (fuente o aportante seudónimo, fecha), variante/región,
estado de revisión, licencia y alcance del consentimiento (educativo,
investigación, comercial, entrenamiento de IA). Sin estos campos un aporte
no puede compartirse después. Las regiones se modelan como catálogo editable
validado con hablantes; no se fijan valores sin confirmación.

## Restricciones conocidas
- Lathrop 2007 permite reproducción no lucrativa sin alteraciones: no puede
  incluirse en exportaciones de uso comercial.
- Grabaciones de voz son datos personales: consentimiento propio.
- Asesoría legal pospuesta, pero tener presentes: Ley Federal de Protección
  del Patrimonio Cultural de los Pueblos y Comunidades Indígenas y
  Afromexicanas (2022), artículo 2 constitucional, Convenio 169 de la OIT,
  ley de protección de datos personales y derechos de autor de materiales.
- Un intérprete médico automático no es objetivo a corto plazo; para salud
  se priorizan glosarios revisados y apoyo a intérpretes humanos.

## Aportación voluntaria
No habrá sistema de pagos en la app ni datos bancarios personales en ella.
Opción prevista: sección "Apoya el proyecto" con enlace a una página web
externa o contacto. Antes de publicarla verificar las políticas vigentes de
Google Play y App Store sobre donativos, y obligaciones fiscales de recibir
donativos como persona física. Una figura legal (p. ej. asociación civil)
queda para cuando el proyecto lo justifique.

## Fases
0. Este documento y formato de exportación del corpus (sin backend).
1. Catálogo de la app con variante, licencia y estado de revisión por
   entrada (cambio de esquema: requiere aprobación). iOS con Mac.
2. Repositorio juchari-corpus: PostgreSQL, exportaciones, API de lectura.
   La app descarga actualizaciones del corpus.
3. Aportes desde la app con consentimiento, cola offline y moderación.
4. Panel de revisores, socios con licencia y servicios (glosarios).
