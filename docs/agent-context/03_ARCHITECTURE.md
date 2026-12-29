# Arquitectura técnica

Se conserva feature-first y Clean Architecture pragmática:
Widget → Controller → UseCase → Repository → LocalDataSource → SQLite.
GetIt construye infraestructura y casos de uso; Riverpod expone estado de UI.
GoRouter coordina rutas. StateNotifier no se migra automáticamente.

Domain contiene entidades y contratos, sin Flutter ni SQLite. Data mapea filas
y ejecuta consultas. Presentation representa carga, vacío, contenido y error.
El catálogo JSON es infraestructura de contenido y no una segunda base de
datos de favoritos. Tema y componentes verdaderamente comunes irán en core.
Favoritos tendrá feature propia reutilizando Word. Categorías comienza dentro
de Dictionary. Créditos tendrá una vista propia y leerá metadatos del catálogo.

A diferencia de SurtiDespensa, aquí se conservan casos de uso, GetIt y Riverpod
porque ya forman parte del proyecto. No se añade Supabase ni otro backend.

## Mapa
lib/features/map: MapRepository lee comunidades y palabras de SQLite y los
contornos de assets/map/outline.json. GetVoicesMapUseCase agrupa palabras por
comunidad. CommunityMap dibuja con CustomPainter, sin paquete ni servicio de
mapas. Reutiliza Word y WordCard. El contorno se regenera con
tool/build_map_outline.py.

## Implementación de las vistas
AppShell concentra fondo y navegación inferior; las pantallas son desplazables.
AppTheme, AppSurface, PageHeading y StatusPanel son los componentes comunes.
DictionaryController usa un número de solicitud para descartar respuestas viejas.
WordDetail usa un FutureProvider con GetWordDetailUseCase porque no mantiene
estado editable propio. FavoritesController es compartido para coherencia entre
lista, detalle y favoritos. La escritura se confirma antes de cambiar su estado.
FavoritesLocalDataSource ejecuta SQL y SqliteFavoritesRepository implementa el
contrato. CreditsRepository lee procedencia del asset; sus fallos no bloquean el
detalle de la palabra. Los contratos se sustituyen en pruebas mediante overrides.
