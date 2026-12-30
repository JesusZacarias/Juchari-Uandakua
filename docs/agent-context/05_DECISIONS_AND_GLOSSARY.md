# Decisiones y glosario

- D001: conservar Flutter, Riverpod/StateNotifier, GetIt, GoRouter y sqflite.
- D002: conservar el esquema v1 y corregir mapeos antes de migrar.
- D003: catálogo local JSON con IDs estables y fuentes por entrada.
- D004: no borrar contenido ausente de un lote ni favoritos durante importación.
- D005: créditos forman parte del MVP; colaboradores con consentimiento.
- D006: diez entradas documentadas para probar, pendientes de revisión local.
- D007: sqflite_common_ffi solo para probar SQLite real en escritorio; producción
  móvil conserva sqflite. Aporta evidencia de transacciones e integridad a cambio
  de una dependencia de desarrollo.

Repository: contrato de acceso a datos. DataSource: operaciones específicas de
SQLite. Controller: acciones y estado dibujable. Transacción: todas las
escrituras se confirman juntas o ninguna. Idempotencia: repetir una operación
con el mismo contenido no crea duplicados. Seed: lote inicial empaquetado.
Migración: cambio versionado del esquema conservando datos existentes.

Pendientes: confirmar plataforma definitiva, comunidad/variante de las hojas,
fuente futura y permisos para distribución pública del catálogo definitivo.

- D008: adaptar Android a las plantillas del SDK instalado para resolver Java 25 /
  Gradle 8.12. Referencias: https://docs.gradle.org/current/userguide/compatibility.html
  y https://developer.android.com/build/releases/agp-9-1-0-release-notes .
  Introduce actualización de herramientas, sin cambios en esquema o arquitectura.
- D009 (REEMPLAZADA por D034): búsqueda literal con toLowerCase de Dart después de filtrar categoría en
  SQLite; evita limitación ASCII de NOCASE y comodines involuntarios. Coste O(n)
  adecuado al lote inicial; medir e indexar antes de ampliar considerablemente.
- D010: integration_test del SDK para comprobar el recorrido en Android y capturar
  evidencia; las capturas se inspeccionan, no equivalen a comparación golden.
- D011: iconografía de libro provisional en Home; no reconstruir emblemas culturales.

- D012: fijar las versiones dinámicas runner/rules 1.2+ y espresso-core 3.3+
  que declara integration_test en Android a 1.2.0 y 3.3.0 respectivamente.
  Evita resolver metadatos de versiones en cada build. Revisar al actualizar
  Flutter; no cambia dependencias de negocio ni configuración global.

- D013: retirar dependencias sin uso (dio, connectivity_plus, json_annotation,
  intl, path_provider, collection). Ninguna se importaba; dio y
  connectivity_plus contradecían el enfoque offline-first y la segunda añadía
  ACCESS_NETWORK_STATE al APK. Verificado: analyze sin problemas, 37 pruebas y
  APK debug compilado. Reincorporar solo cuando una función real lo requiera.
- D014: AGENTS.md es la fuente única de instrucciones para cualquier agente;
  CLAUDE.md solo la importa. No duplicar reglas por herramienta.

Decisiones de dirección (planes, sin implementación; ver 10_DATA_PLATFORM_VISION.md):
- D015: la plataforma de corpus es un proyecto separado; la app es su primer
  cliente. El contrato común es el formato de exportación y después la API.
- D016: ningún aporte de usuarios se acepta sin procedencia, variante/región,
  estado de revisión, licencia y alcance de consentimiento.
- D017: infraestructura portable: PostgreSQL, SQL plano, PostgREST y
  almacenamiento compatible con S3. Supabase es candidato, pendiente de
  autorización por ser servicio de pago.
- D018: sin sistema de pagos ni datos bancarios personales en la app; la
  aportación voluntaria se hará por enlace o contacto externo.
- D019 (2026-12-15, REEMPLAZADA por D020): se posponen la ampliación del catálogo y el proyecto
  corpus hasta el final; la prioridad vuelve a la app. Antes de usar el
  diccionario físico del usuario como fuente se revisará su licencia.

Rumbo aprobado el 2026-12-29 (ver ../PROPUESTA_PROYECTO.md):
- D020: el contenido va primero. Orden: acervo, app, herramientas futuras.
- D021: primera variante Nurio (Paracho, Meseta); primer público, personas que
  no conocen la lengua.
- D022: el acervo empieza como hoja de cálculo y audios, sin servidor.
- D023: las canciones no van en la v1. Primero un cancionero autorizado con
  traducción humana; el análisis automático sería un servicio aparte.
- D024: palabras, audio y cultura siempre gratis. Una suscripción solo podría
  cubrir herramientas con costo por uso. D018 sigue vigente en la app.
- D025: las 10 palabras de Lathrop son de prueba; se retiran antes de publicar
  salvo permiso del ILV. Se quitarán las tarjetas Aprender y Progreso.
- D026: control en la semana 4; sin revisor fluido no se sigue programando.
- D027: validación aprobada: nada se publica solo, revisa alguien de la misma
  comunidad y los revisores entran por recomendación (../content/colaboracion.md).
- D028 (PRECISADA por D037): la difusión en redes empieza cuando exista una versión que mostrar.
- D029: mapa por comunidades con datos de INEGI, ampliado con aportes propios.
  El atlas de Leiden se consultará cuando esté disponible; no se depende de él.
- D030: toda palabra y texto muestra su fuente, y Créditos la ficha completa.
  Citar no sustituye el permiso (../content/fuentes.md).
- D031: el repositorio es público. No se suben datos personales, consentimientos,
  audios originales ni libros escaneados.
- D032: Flutter 3.50.1 en todos los equipos; Gradle 9.5.0, AGP 9.3.1 y Kotlin
  2.4.20. Sustituye las versiones de D008. Se actualiza en ambos equipos a la vez.
- D033: se prueba iOS en la Mac de la oficina y Android en casa, con un solo
  código. Publicar en App Store sigue pendiente: exige membresía anual de pago.
- D034: esquema v2 aprobado. Búsqueda tolerante a acentos y apóstrofos con copias
  normalizadas; las coincidencias con la grafía exacta aparecen primero.
- D035: la firma de Apple vive en ios/Flutter/Signing.xcconfig, ignorado por Git.
- D036: votación por comunidad aprobada: "se dice distinto" no es rechazo y un
  revisor da el visto bueno. Se busca una grabación publicada por forma y
  comunidad, y reconocimiento opcional a quien colabora
  (../content/colaboracion.md).
- D037: el autor pide probar con familia y amigos y contactar a creadores solo con
  la app publicada y estable. La prueba cerrada de Google cubre esa etapa. Las
  cuentas y la colaboración llegan después (../LANZAMIENTO.md).
- D038: audioplayers para reproducir voces incluidas en la app, aprobado por el
  autor. Las palabras retiradas se declaran en el catálogo y salen con su favorito
  (../changes/004-audio-importer.md).
- D039: colaboración por invitación, sin exigir título, con los papeles Voz y
  Acompañante y constancia a petición. Precisa D027 y D036
  (../content/colaboracion.md).
- D040: abecedario con voz en la versión 1. Alfabeto por confirmar
  (../content/abecedario.md).
- D041: se muestra por región y se guarda por pueblo; una forma igual en varios
  pueblos lleva una sola grabación. El detalle por pueblo se abre cuando haya
  contenido (../content/regiones.md). Precisa D029 y D036.
- D042: otra persona de la misma comunidad basta para confirmar palabras cotidianas;
  abecedario y textos requieren especialista. Precisa D026 y D027.
- D043: base cerrada de significados, a partir de la lista IDS de Key y Comrie; esquema
  v3 con significado, forma y testimonio. Se publica con 300 significados, 100 con voz.
- D044: una forma se confirma con dos personas de la misma comunidad, o con una persona
  y una fuente publicada que coincida. Precisa D042. Segunda comunidad: Santa Cruz
  Tanaco (../ESTRUCTURA_DESARROLLO.md).

Forma: manera concreta de decir y escribir un significado.
Testimonio: persona, comunidad o fuente que respalda una forma.
Corpus: conjunto de datos lingüísticos con procedencia, revisable y exportable.
Exportación: versión publicada del corpus en archivos, independiente de la API.
