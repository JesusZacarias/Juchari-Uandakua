# Retomar el proyecto

Punto de entrada para continuar desde cualquier equipo. Dile al asistente:
**"Retomemos el proyecto"**. Debe leer este archivo, `AGENTS.md` y
`docs/agent-context/README.md`, revisar `git status` y `git log`, y proponer el
primer pendiente abierto. Actualizado: 2026-12-30.

## En una frase
Juchári Uandákua es una app gratuita para conocer la lengua p’urhépecha con la voz
de cada comunidad. Empieza por Nurio y construye un acervo reutilizable.

## Preparar el equipo
Rama de trabajo: `docs/definicion-proyecto`. Flutter 3.50.1. Pasos en ENTORNO.md.
```sh
git switch docs/definicion-proyecto
git pull
flutter pub get
flutter test
flutter run
```

## Hecho
- [x] Rumbo, reglas de colaboración, fuentes y consentimiento (borrador).
- [x] Android e iOS compilan; la app abre en un iPhone físico.
- [x] Base v2: un significado, muchas palabras por comunidad.
- [x] Búsqueda sin necesidad de acentos.
- [x] Mapa de voces con Nurio y datos de INEGI.
- [x] Transiciones con fondo opaco (por confirmar en el teléfono).
- [x] A1. Reproducir voces en listas, mapa y detalle.
- [x] A2. Convertidor de la hoja y los audios (changes/004-audio-importer.md).
- [x] Lista base de 300 significados (`docs/content/significados-base.csv`), por
      revisar con hablantes.

## Etapa actual: 1, solo el autor
Las seis etapas y sus condiciones están en LANZAMIENTO.md. Los creadores de
contenido la reciben ya publicada y estable, no como demo.

El orden de trabajo vigente está en ESTRUCTURA_DESARROLLO.md, aprobado el 2026-12-30.

## Falta para publicar la primera versión

### Contenido (personas)
- [ ] C1. Grabar 10 palabras de Nurio en m4a, llenar `primeras-10-nurio.csv` y
      entregarlas en `docs/content/privado/`. Pasos: `docs/content/README.md`.
- [ ] C2. Otra persona de Nurio las confirma. Quien graba en Tanaco no puede confirmar
      Nurio.
- [ ] C3. Llegar a 30 palabras confirmadas (etapa 2) y después a 300 significados,
      100 con voz (etapa 3).
- [ ] C4. Las mismas 10 palabras en Santa Cruz Tanaco. Falta agregarla al catálogo.
- [ ] C5. Fotos de portada y página legal de los libros (diccionario e historia).
      Se toman el 2026-12-29 y se comparten el 2026-12-30.
- [ ] C7. Corregir con el familiar `docs/content/abecedario.md` y grabar ejemplos.
- [ ] C8. Especialista que revise abecedario y textos. No frena las palabras.
- [ ] C6. Quitar las 10 palabras de Lathrop, o permiso escrito del ILV.

### App
- [ ] A4. Palabra del día y compartir como imagen. *Por aprobar.*
- [ ] A5. Emblema e ícono definitivos; hoy son provisionales.
- [ ] A7. Pantalla del abecedario. *Espera a C7.*
- [ ] A9. Esquema v3: significado, forma y testimonio; convertidor y pantallas.
- [ ] A8. Mapa y palabras agrupados por región (`docs/content/regiones.md`). Con A9.
- [ ] A3. Textos culturales con fuente.
- [ ] A6. Probar en el Android de casa y cerrar y abrir para revisar favoritos.

### Publicación
- [ ] P1. Respaldar los audios originales en dos lugares privados.
- [ ] P2. Elegir identificador definitivo y correo del proyecto. *Decide el autor.*
- [ ] P7. Llenar responsable y contacto en el formulario y el consentimiento.
- [ ] P3. Política de privacidad corta, para una app sin cuentas.
- [ ] P4. Cuenta personal de Google Play y llave de firma respaldada.
- [ ] P5. Lista de 15 a 20 personas con Android para la prueba cerrada.
- [ ] P6. Forma sencilla de recibir comentarios y registro de lo corregido.

### Está lista cuando
Una persona ajena busca una palabra, la escucha, ve en el mapa dos comunidades que
la dicen, y entiende cómo colaborar, sin ayuda.

## Después de publicar
- [ ] Material para creadores de contenido y difusión.
- [ ] Grabar desde la app (antes A3, modo colaborador).
- [ ] Decidir servidor, costo y responsable de los datos. *Requiere aprobación.*
- [ ] Aviso de privacidad antes de recibir voces del público.
- [ ] Cuentas solo para colaborar, aportes desde la app, votación (reglas aprobadas),
      reconocimiento y una sola grabación por palabra:
      `docs/content/colaboracion.md`.

## Decisiones que esperan al autor
1. ¿Se aprueba el detalle de reconocimiento y de una sola grabación por palabra?
2. ¿Se aprueba A4?
3. ¿Qué alfabeto se usa en Nurio: auani o awani (`docs/content/abecedario.md`)?

## Cuidados
- El repositorio es público: sin audios originales, contactos, consentimientos,
  libros escaneados ni el identificador de Apple.
- Commit y push antes de cambiar de equipo.
- No atribuir a una comunidad palabras cuya procedencia no se conoce.
