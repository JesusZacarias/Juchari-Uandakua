# Juchári Uandákua: definición del proyecto

Estado: rumbo APROBADO por el autor el 2026-12-29. Es la definición del
proyecto; `docs/agent-context/` la desarrolla. El código aún no la refleja.
La forma de validar aportes está aprobada: `docs/content/colaboracion.md`.

## Propósito
Dar a conocer la lengua y la cultura p'urhépecha con contenido confiable, y
reunir ese contenido de forma que sirva para otros proyectos.

- **Primer público:** personas que no conocen la lengua.
- **Primera variante:** Nurio, municipio de Paracho, Meseta / Sierra.
- **Promesa de la v1:** escuchar palabras reales, dichas por una persona de la
  Meseta, entender qué significan y conocer su contexto.

## Condiciones reales
- Menos de 5 horas por semana: como máximo unas 60 horas en 12 semanas.
- Sin presupuesto: nada que genere un costo mensual.
- Hay contacto directo con la comunidad de Nurio y quien grabe las primeras
  palabras. Otros colaboradores posibles están sin confirmar.
- Hay contacto con hablantes de Nurio y de Santa Cruz Tanaco. Falta quien confirme en
  cada comunidad y un especialista para el abecedario y los textos.

## Tres piezas, en este orden
1. **Acervo:** palabras, significados, audio, región, fuente y permisos. Es lo
   más valioso y lo que reutilizarán los demás proyectos. Empieza como una
   hoja de cálculo y una carpeta de audios, sin servidor.
2. **App:** muestra el acervo sin conexión e invita a colaborar.
3. **Herramientas futuras:** canciones, traducción, juegos. Usan el acervo.

## Versión 1
Incluye:
- 300 significados con al menos una forma confirmada, 100 con voz
  (`docs/ESTRUCTURA_DESARROLLO.md`).
- Búsqueda en ambos sentidos, tolerante a acentos y a la letra ï.
- 5 a 8 textos culturales breves con fuente.
- Botón "Quiero colaborar" que abre un formulario o contacto externo.
- Mapa de comunidades con datos de INEGI, un punto por comunidad.
- Abecedario con la voz de un hablante (`docs/content/abecedario.md`).
- Favoritos y créditos, que ya existen; fuente visible en cada entrada.

No incluye: cuentas, servidor, juegos, progreso, traducción automática,
análisis de canciones, pagos ni aportes desde dentro de la app.

## Datos mínimos por entrada
| Campo | Regla |
|---|---|
| Palabra | Como la escribe la fuente o el hablante |
| Significado en español | Obligatorio |
| Audio | En al menos 100 significados de la v1 |
| Región y comunidad | Obligatorio; no se supone |
| Fuente o persona | Nombre solo con consentimiento |
| Revisión | Pendiente o revisada, y por quién |
| Permiso de uso | App, investigación, comercial, entrenamiento de IA: por separado |

"Público en internet" no significa "libre de usar". Sin permiso claro, una
obra se cita o se enlaza; no se copia su contenido.

## Canciones
**No va en la v1. Después sería un servicio aparte que la app consulta.**

- Necesita internet y servidores con costo; la app funciona sin conexión.
- Existen modelos de voz que incluyen p'urhépecha (`tsz`): MMS de Meta y
  Omnilingual ASR, que también lista `pua`. No se ha medido su calidad, y
  transcribir canto con música es más difícil que transcribir habla.
- No se encontró un traductor p'urhépecha-español listo para usar. La
  documentación consultada de NLLB/FLORES-200 no lista la lengua.
- Una letra mal traducida y presentada como correcta daña la confianza.
- Las canciones tienen derechos de autor.

Primer paso viable: **cancionero** con 3 a 5 canciones autorizadas, letra
original y traducción hecha por personas. Tiene valor por sí mismo y produce
los pares de texto que un traductor necesitaría.

Se reconsidera la versión automática cuando haya permiso de uso para IA, un
conjunto de prueba revisado por hablantes y una medición aceptable.

## Dinero
- Diccionario, audio y cultura: siempre gratis.
- v1: sin ingresos, porque no debe tener costos mensuales.
- Después: donaciones fuera de la app (redes o sitio web) y convocatorias
  culturales (PACMyC; confirmar bases vigentes de Michoacán). Google Play
  restringe enlazar a pagos externos desde la app: revisar antes de incluirlo.
- Suscripción: solo si una herramienta con costo real por uso demuestra
  demanda. Nunca para cobrar por palabras que la comunidad aportó.
- MMS tiene licencia no comercial (CC BY-NC 4.0), por lo que no conviene para
  una función de pago. Omnilingual ASR se publica con Apache 2.0.

## Publicación y difusión
- Redes con el nombre del proyecto y autoría visible. Sin crear una empresa.
- Recomendado: cuenta personal de Google Play. Muestra nombre legal, país y
  correo; si se monetiza ahí, también la dirección completa.
- Una cuenta personal nueva exige 12 testers durante 14 días seguidos.
- Etapas en `docs/LANZAMIENTO.md`: autor, familia, prueba cerrada, publicación
  discreta y solo entonces creadores de contenido.

## Qué pasa con lo actual
| Elemento | Propuesta |
|---|---|
| Código Flutter, SQLite, favoritos y pruebas | Conservar |
| 10 palabras de Lathrop | Retirar antes de publicar, salvo permiso del ILV |
| Tarjetas Aprender y Progreso | Quitar: anuncian algo que no existe |
| Esquema de datos | Migrar: región, fuente, revisión, permisos y audio |
| Decisión D019 (posponer catálogo) | Revertir: el contenido va primero |
| Visión de plataforma (documento 10) | Conservar como futuro, sin construir |

## Plan de 12 semanas
Referencia inicial. El orden vigente es el de `docs/LANZAMIENTO.md`; la semana 12
corresponde a la prueba con familia y amigos.

| Semanas | Trabajo | Se cumple si |
|---|---|---|
| 1 a 4 | Grabar 10 palabras; conseguir un revisor fluido | Un hablante fluido de Nurio revisó las 10 |
| 5 a 8 | Grabar y revisar | Hay 50 entradas completas |
| 9 a 11 | Adaptar la app y llegar a 100 | Funciona en un teléfono físico |
| 12 | Probar con 10 personas | 7 encuentran y escuchan una palabra sin ayuda |

**Control en la semana 4:** sin revisor fluido no se programa más. Se sigue buscando
o se cambia el proyecto a un sitio cultural con fuentes citadas.

## Preguntas abiertas
1. ¿Quién será el primer revisor fluido de Nurio?
2. ¿Quién decide sobre el acervo además del autor del proyecto?
3. ¿Qué usos se permitirán a terceros?
4. ¿Se añaden "Palabra del día" y "Compartir palabra" a la v1?
