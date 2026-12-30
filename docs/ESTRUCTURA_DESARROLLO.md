# Estructura para construir la base

Estado: APROBADA por el autor el 2026-12-30, incluido el esquema de datos v3. El
esquema y las pantallas todavía no están programados.

## La idea que evita lo imposible
No se persigue "todas las palabras". Se fija una **lista cerrada de significados en
español** y se busca cómo se dice cada uno. Así hay avance medible: 120 de 300.

Lista de referencia: Intercontinental Dictionary Series, versión de Key y Comrie, con
1,310 significados en 22 temas y su equivalente en español [1]. Licencia CC BY 4.0: se
puede usar y adaptar dando crédito. Trae significados, no palabras p’urhépecha. Se quita
lo que no corresponda (cocodrilo, ancla) y se agrega lo propio de la región.

| Nivel | Significados | Para qué |
|---|---|---|
| Piloto | 10 | Probar el proceso con Nurio y Tanaco |
| Base | 300 | Publicar la primera versión |
| Amplia | 600 | Primeras actualizaciones |
| Completa | cerca de 1,300 | Meta de largo plazo |

La lista de 300 está en content/significados-base.csv: 15 temas, 274 significados de IDS
y 26 agregados para la región, como metate, rebozo o los saludos. Es una selección
inicial, por revisar con hablantes. Algunos nombres se adaptaron al español de México
(ají a chile, montaña a cerro); la referencia IDS conserva el origen. Un significado puede
no tener equivalente exacto: se anota, no se fuerza.

## Tres cosas separadas
Hoy una fila mezcla la palabra, el pueblo y la voz. Si dos pueblos dicen lo mismo, la
palabra se repite. Se propone:

| Pieza | Qué es | Ejemplo sintético |
|---|---|---|
| **Significado** | La idea en español | significado 1 |
| **Forma** | Una manera de decirlo y escribirlo | forma A, forma B |
| **Testimonio** | Quién o qué lo respalda: pueblo, voz, libro, fecha, revisión | forma A: Nurio con voz, Tanaco sin voz, un libro con página |

- Misma escritura y mismo significado: **una sola forma** con varios testimonios.
- Palabras distintas: dos formas del mismo significado. Ninguna es "la correcta".
- Si solo cambian un acento o un signo, el sistema **avisa y decide una persona**. No se
  unen solas: karáni y kárani figuran con significados distintos en la fuente consultada.
- Cada forma indica si es **palabra p’urhépecha** o **préstamo adaptado del español**. Lo
  decide una persona. Un préstamo es una forma válida: se muestra como se usa, junto a la
  otra si existe en otro pueblo.
- Las expresiones van aparte de las palabras sueltas, con su propio significado.

## Formas de colaborar
| Aporte | Qué agrega |
|---|---|
| Voz | Un testimonio con audio a una forma que ya existe |
| Palabra | Una forma nueva, aunque no haya audio |
| Ambas | Forma nueva y su voz |
| Aclaración | Corrige escritura, significado o uso; conserva lo anterior |
| Confirmación | "Así se dice en mi pueblo", sin grabar |

Antes de aceptar una palabra, se busca si el significado y la forma ya existen.

## Cuándo una forma queda confirmada
Dos testimonios independientes:
- dos personas de la **misma comunidad**, o
- una persona hablante y una fuente publicada que coincide.

Un hablante de Tanaco no confirma cómo se dice en Nurio, ni al revés. Dos libros no
bastan sin un hablante, y dos libros que se copian cuentan como uno.

## Fuentes encontradas
No encontré un diccionario completo, actual y con licencia abierta.

| Fuente | Aporta | Uso |
|---|---|---|
| Key y Comrie, IDS [1] | 1,310 significados en español | Abierto, CC BY 4.0. Esqueleto de la base |
| Wikcionario en inglés [2] | 196 entradas purépechas | CC BY-SA 4.0: crédito y misma licencia en lo derivado. Grafías mezcladas |
| Lathrop, ILV | Vocabulario bilingüe | Pedir permiso; hoy solo pruebas |
| Velásquez Gallardo, FCE, 1978 [3] | Diccionario en ambos sentidos | Consultar. Pedir permiso al FCE para algo más |
| AULEX, Rodríguez Villegas [4] | Vocabulario descargable | No vi licencia; escribir al autor |
| Gilberti, 1559 | Vocabulario histórico | Obra antigua; revisar derechos de la edición moderna. No refleja el habla actual |
| Libros del autor | Por identificar | Faltan portada y página legal |

Consultar no es copiar: el libro ayuda a encontrar y comprobar una palabra; la app
publica la forma confirmada por un hablante y cita la fuente. No se vacía un diccionario
completo sin permiso, aunque se cite (content/fuentes.md).

## Orden de trabajo
1. **Cimientos.** Identificar libros, elegir alfabeto y pedir permisos.
2. **Lista.** Elegir los 300 significados, por temas.
3. **Datos v3.** Significado, forma y testimonio; adaptar convertidor y pantallas.
   Conserva favoritos.
4. **Piloto.** Las mismas 10 palabras en Nurio y Tanaco. Medir cuánto tarda cada una.
5. **Base.** Completar 300 por temas: familia, cuerpo, casa, comida, animales, campo,
   números, tiempo, acciones y saludos.
6. **Abecedario y textos culturales.**
7. **Pruebas y publicación**, según LANZAMIENTO.md.

Los pasos 1 y 2 van antes que 3. El 6 puede avanzar junto con el 5.

## Lista para publicar
- 300 significados con al menos una forma confirmada.
- 100 de ellos con voz.
- Abecedario con voz, revisado por un especialista.
- Nurio y Tanaco comparables en al menos 30 significados.
- Todo con fuente y permiso; sin las palabras de prueba de Lathrop.
- Lo que falta se dice: "Aún no sabemos cómo se dice. ¿Nos ayudas?"

Si el piloto muestra que 300 toma demasiado, se publica por temas completos, no con
huecos en todos.

## Fuentes de este documento
1. https://ids.clld.org, lista Key-2016-1310 en https://concepticon.clld.org
2. https://en.wiktionary.org/wiki/Category:Purepecha_lemmas
3. https://searchworks.stanford.edu/view/260647
4. https://aulex.org/es-trs/
