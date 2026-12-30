# Capturar palabras

Usa words-template.csv en una hoja de cálculo, codificación UTF-8. Una fila por
palabra **y por comunidad**: si Nurio y otra comunidad la dicen distinto, son dos filas.

## Qué palabras buscar
significados-base.csv tiene los 300 significados de la primera versión; los 10 del
piloto llevan nivel "piloto". Selección propia basada en Key y Comrie, Intercontinental
Dictionary Series (https://ids.clld.org), CC BY 4.0, con cambios.

## Primera sesión: 10 palabras
Pregunta por el español; escribe y graba lo que diga la persona:
madre, padre, agua, casa, maíz, tortilla, fuego, sol, perro, gracias.
Si no hay equivalente exacto, anótalo en notes. No completes con internet.

## Cómo grabar
1. Pide consentimiento con consentimiento.md antes de grabar.
2. Lugar silencioso, teléfono a un palmo de la boca.
3. La persona dice la palabra dos veces, con una pausa.
4. Un archivo por palabra: nurio-h01-agua.m4a (comunidad, código de la persona y
   significado en español, sin acentos ni espacios).
5. Conserva el original sin editar y una copia de respaldo.

## Entregar las primeras 10
1. Copia piloto-nurio.csv y piloto-tanaco.csv a docs/content/privado/. Escribe ahí word_pur y
   los permisos; lo demás ya viene lleno.
2. Audio: **m4a**, el formato normal de Notas de voz del iPhone. También sirven
   wav y mp3. En Ajustes, Notas de voz, Calidad de audio, elige Comprimida: la
   versión sin pérdida no suena en todos los Android. Evita mandarlo por WhatsApp, porque vuelve a comprimirlo.
3. Carpetas: docs/content/privado/audios/nurio/ y audios/tanaco/. Las fotos de libros van en
   docs/content/privado/libros/.
4. Del iPhone a la Mac: AirDrop. A la PC de casa: cable o una carpeta privada en
   la nube. Git ignora privado/, así que **no viaja con git pull** y hay que
   crearla en cada equipo.
5. Avísale al asistente. Puede revisar formato, duración, volumen y silencios,
   pero no confirmar la pronunciación ni la escritura: eso lo hacen el hablante y
   otra persona de su comunidad (colaboracion.md).

## Columnas
Cada fila es lo que dijo **una persona de una comunidad**.

| Columna | Qué va |
|---|---|
| id | Vacía. Si la misma persona da dos formas, un id propio en la segunda: nurio-h01-agua-2 |
| word_es | Un significado de significados-base.csv |
| word_pur | Como se escribe con el alfabeto elegido |
| origin | purepecha, prestamo (adaptada del español) o vacía si no se sabe |
| distinct_form | si, solo cuando el convertidor avisa que se parece a otra y es distinta |
| phonetic | Vacía si no consta. No deduzcas la pronunciación |
| community | Donde esa persona aprendió a hablar: Nurio o Santa Cruz Tanaco |
| speaker_code | Código, nunca el nombre. Un código por persona en todo el proyecto |
| audio_file | Nombre del archivo; vacía si no hay voz |
| review_status | pendiente, revisada o en_duda |
| reviewer_code, reviewer_community | Quién confirma y de dónde: la misma comunidad |
| confirm_source, confirm_page | O el libro que coincide, por su clave en fuentes.md |
| permission_* | si o no. Vacío significa no |
| category | Solo si el significado no está en la lista base |
| notes | Privada; no pasa a la app |

## Privacidad
El CSV usa códigos (H01, H02). La relación entre código, nombre y contacto, los
consentimientos firmados y los audios originales van fuera del repositorio. Si
los guardas aquí por comodidad, usa la carpeta privado/, que Git ignora.

## Pasar la hoja a la app
Desde la raíz del proyecto. Sirve igual en Mac y Windows.
```sh
dart run tool/import_words.dart docs/content/privado/piloto-nurio.csv --revisar
dart run tool/import_words.dart docs/content/privado/piloto-nurio.csv
flutter run
```
La primera línea solo explica qué entraría y qué falta en cada fila. La segunda
actualiza assets/content/catalog.json y copia los audios a assets/audio/, ya sin
datos incrustados. Eso sí se sube a GitHub y es público.

Para escuchar en tu teléfono palabras que aún nadie revisó, agrega
`--con-pendientes`. El permiso sigue siendo obligatorio. No subas ese resultado:
repite el comando sin la opción y saldrán de nuevo.

Para retirar una palabra, escribe no en permission_app y repite el comando.
Reglas completas: ../changes/004-audio-importer.md.
