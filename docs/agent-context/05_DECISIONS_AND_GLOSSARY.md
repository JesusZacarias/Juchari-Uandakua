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
- D009: búsqueda literal con toLowerCase de Dart después de filtrar categoría en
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
- D019 (2026-12-15): se posponen la ampliación del catálogo y el proyecto
  corpus hasta el final; la prioridad vuelve a la app. Antes de usar el
  diccionario físico del usuario como fuente se revisará su licencia.

Corpus: conjunto de datos lingüísticos con procedencia, revisable y exportable.
Exportación: versión publicada del corpus en archivos, independiente de la API.
