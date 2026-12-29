# Capturar palabras

Usa words-template.csv en una hoja de cálculo, codificación UTF-8. Una fila por
palabra **y por comunidad**: si Nurio y otra comunidad la dicen distinto, son dos filas.

## Primera sesión: 10 palabras
Pregunta por el español; escribe y graba lo que diga la persona:
madre, padre, agua, casa, maíz, tortilla, fuego, sol, perro, gracias.
Si no hay equivalente exacto, anótalo en notes. No completes con internet.

## Cómo grabar
1. Pide consentimiento con consentimiento.md antes de grabar.
2. Lugar silencioso, teléfono a un palmo de la boca.
3. La persona dice la palabra dos veces, con una pausa.
4. Un archivo por palabra: nurio-H01-0001.m4a (comunidad, hablante, número).
5. Conserva el original sin editar y una copia de respaldo.

## Columnas
- word_pur, word_es, region, community y speaker_code: obligatorias.
- id: se asigna una vez y no cambia.
- phonetic y source_page: vacías si no constan. No deduzcas pronunciación.
- source: persona (con su código) o publicación.
- review_status: pendiente, revisada o en_duda.
- reviewer_code: distinto de speaker_code.
- permission_*: si o no. Vacío significa no.

## Privacidad
El CSV usa códigos (H01, H02). La relación entre código, nombre y contacto, los
consentimientos firmados y los audios originales van fuera del repositorio. Si
los guardas aquí por comodidad, usa la carpeta privado/, que Git ignora.

## Estado técnico
La app importa assets/content/catalog.json; no lee este CSV. Ese formato ya admite
comunidad, revisión y la ruta del audio, pero falta el convertidor desde el CSV y
la app todavía no reproduce audio. Los permisos se quedan en la hoja.
