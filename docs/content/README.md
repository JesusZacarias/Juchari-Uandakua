# Capturar tus palabras en papel

Empieza con words-template.csv, codificación UTF-8. Una fila por entrada.
word_pur y word_es son obligatorios. id lo asignaremos una vez y después se
conserva. category es una etiqueta editorial en español. phonetic, region y
source_page quedan vacíos cuando no constan. No deduzcas pronunciación.
source identifica libro, autor o persona; notes conserva dudas de transcripción.
No publiques datos personales sin consentimiento.

Revisaremos la captura antes de convertirla al formato de
assets/content/dictionary_v1.json: content_version, sources, categories, words
y examples. Cada palabra debe referenciar categoría y fuente existentes.
Las páginas del lote inicial son las impresas (1–2), equivalentes a páginas
7–8 del PDF. Los ejemplos y la pronunciación permanecen vacíos.

La app importa el JSON empaquetado. La importación de un CSV elegido por el
usuario aún no está implementada. El formato de captura puede ser rellenado
en una hoja de cálculo o editor sin modificar el esquema de SQLite.

La procedencia se consulta en sources y source_id/source_page de cada palabra.
Estado del lote: documentado, pendiente de revisión comunitaria. Para el lote
definitivo se revisará variante, transcripción y condiciones de distribución.
