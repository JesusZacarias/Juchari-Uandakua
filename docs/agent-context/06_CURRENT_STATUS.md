# Estado actual — MVP local

Actualización 2026-12-29: rumbo nuevo aprobado e incremento 003 implementado: base
v2, búsqueda tolerante y mapa con Nurio. Resultados y límites en
../changes/003-data-v2-map.md. Las secciones de más abajo describen el MVP
anterior; donde difieran, valen los incrementos 003 y 004.

Actualización 2026-12-30: la app reproduce voces y existe el convertidor desde la
hoja de captura (../changes/004-audio-importer.md). La base está en la versión 3 y el
mapa se consulta por región (../changes/005-data-v3-regions.md), que manda donde difiera
de lo anterior. Aún no hay voces reales.

La v1 y la v2 abrieron en un iPhone 15 Pro Max físico en modo profile, según la
prueba del autor. Pendientes puntuales y avance: ../RETOMAR.md.

Verificación de la v1 en macOS con Flutter 3.50.1: flutter test, 37 pruebas aprobadas.
flutter analyze: 27 avisos informativos porque esa versión marca como obsoleto
package:flutter/material.dart y propone package:material_ui. Sin errores. No se
migró. APK debug arm64 compilado en macOS tras alinear Gradle 9.5.0, AGP 9.3.1 y
Kotlin 2.4.20 con la plantilla de Flutter (D032). No se ejecutó en ningún
teléfono ni emulador Android en esta etapa.

iOS: primera compilación, con Xcode 27.3. La app abre en un iPhone 17 virtual
(iOS 27.3) e integration_test/mvp_flow_test.dart aprobó. Flutter migró el
proyecto iOS: mínimo iOS 15.0, Swift Package Manager y UIScene. Falta la
v2 en un iPhone físico y la persistencia tras cerrar la app en iOS.

Avances de esta etapa: definición del proyecto, reglas de colaboración, fuentes y
consentimiento, plantilla de captura, propuesta de datos v2, guía de los dos
equipos y entorno Android e iOS en la Mac.

Para retomar:
1. Preparar cada equipo con ../ENTORNO.md (la Mac está lista; falta casa) y
   ver la app actual en un teléfono.
2. Probar la v2 en iPhone y Android físicos.
3. Seguir con 07_PENDING_FEATURES.md.
4. En paralelo: fotos de portada y página legal del diccionario físico, y las
   primeras 10 grabaciones.

## Implementado
- Home con identidad pastel, búsqueda que conserva el término y accesos.
- Diccionario bilingüe con debounce, categorías de SQLite y búsqueda literal
  Unicode; conserva tildes y ï. Las respuestas antiguas no reemplazan la última.
- Categorías con navegación al filtro correspondiente.
- Detalle con categoría, ejemplos y pronunciación cuando existen, favorito y
  referencia de la fuente. Permite escuchar la palabra si hay grabación.
- Favoritos persistentes, sincronizados entre las pantallas; un error de guardado
  no elimina el favorito del estado visible.
- Créditos con publicaciones, autores, enlace copiable y espacio para futuros
  colaboradores con consentimiento. No se inventan colaboradores.
- Navegación compartida Inicio, Diccionario, Favoritos y Créditos.
- Estados de carga, vacío, error/reintento y rutas inexistentes.
- Interfaz desplazable y pruebas de texto grande (2x) en 320 px.
- Manual HTML, contexto, plantilla de captura y registro de cambios.

## Evidencia de este incremento
flutter analyze: sin problemas. flutter test: 37 pruebas aprobadas. Android: APK debug generado; recorrido del MVP y persistencia entre dos procesos aprobados en Pixel 6 emulado (Skia).
Las pruebas se escribieron primero. La primera ejecución falló porque faltaban
contratos, controladores y vistas; después se implementaron para hacerlas pasar.
Incluyen SQLite real, reglas, coordinación, errores, navegación y accesibilidad.
La prueba integration_test/mvp_flow_test.dart recorre el MVP en Android y su
driver guarda capturas en docs/evidence/mvp/ para inspección visual.

## Configuración Android
Versiones vigentes en ../ENTORNO.md. En el incremento 002 se alineó con las
plantillas del Flutter 3.47 instalado entonces: Gradle 9.3.1, AGP 9.1.0, Kotlin 2.4.0 y bytecode Java/Kotlin 17. Se conserva applicationId
com.example.juchari_uandakua. Nombre visible: Juchári Uandákua. No se cambió
la configuración global de Java ni se modificó SurtiDespensa.

## Límites del producto
Las diez entradas están documentadas, pendientes de revisión comunitaria y de
ampliación con la fuente en papel. No hay cuentas, lecciones, audio, estadísticas
de aprendizaje ni sincronización. Aprender y Progreso aparecen deshabilitados.
El emblema de Home es iconografía de libro provisional, no una insignia cultural
inventada. El recurso gráfico definitivo requiere el original del usuario.
El CSV es plantilla de captura; no existe un selector/importador de CSV en la UI.
Antes de distribución pública: revisar contenido, fuentes, firma e identidad
Android definitiva. El APK debug, cuando esté generado, es para instalación de prueba.

## Verificación Android y revisión visual
Se ejecutaron tres casos Android: guardar un favorito, consultarlo desde otro
proceso después de adb am force-stop y recorrer las seis vistas incluyendo
eliminación y estado vacío. Todos aprobaron. Las 37 pruebas de flutter test
también se repitieron después de corregir el recorte visual de las tarjetas.

Entorno: Pixel 6 emulado, imagen de sistema API 37.2, pantalla 720x1600/densidad
280. Los comandos de integración usaron --no-enable-impeller y
--keep-app-running. El renderer predeterminado cerró el emulador; Skia permitió
completar las pruebas. Queda pendiente comprobar dispositivos físicos con el
renderer predeterminado. No se alteró el renderer de producción en el manifiesto.

Ocho capturas revisadas en docs/evidence/mvp: contenido del árbol Flutter
mediante RenderRepaintBoundary en el Android real emulado. No incluyen barras
del sistema ni constituyen goldens. La captura nativa SurfaceView se bloqueaba.
La revisión detectó letras recortadas por el Material interior de AppSurface;
se movió el padding dentro del área recortada y se repitieron prueba y capturas.

El manual HTML incorpora las capturas y sus enlaces locales están verificados.
No se confirmó su renderizado en navegador: la herramienta bloqueó el protocolo
file:// por su política. No se intentó evadir esa restricción.
