# Etapas hasta el lanzamiento

Pedido del autor (2026-12-29): familia y amigos prueban antes de publicar, y los
creadores de contenido reciben un producto estable. Reglas de Google consultadas ese
día; revisarlas antes de cada etapa.

| Etapa | Quién la usa | Se pasa a la siguiente cuando |
|---|---|---|
| 1. Autor | Solo el autor, en sus teléfonos | 30 palabras con audio y sin fallos graves |
| 2. Prueba interna | 3 a 5 familiares, hasta 100 permitidos | 300 significados confirmados, 100 con voz, y fallos corregidos |
| 3. Prueba cerrada | 15 a 20 familiares y amigos | 12 o más inscritos 14 días seguidos, y la usaron |
| 4. Publicación discreta | Cualquiera, sin campaña | Dos semanas sin fallos graves |
| 5. Difusión | Creadores de contenido y su público | |
| 6. Colaboración con cuenta | Colaboradores invitados | Servidor, privacidad y revisores listos |

Notas:
- La prueba cerrada **es** la prueba con familia y amigos: no son dos procesos.
  Invitar de 15 a 20 da margen si alguien se sale.
- Google pregunta si usaron la app, qué opinaron y qué se corrigió. Guardar los
  comentarios y los cambios desde el primer día.
- Se publica con la base de 300 significados, 100 con voz, y el abecedario
  (ESTRUCTURA_DESARROLLO.md). El piloto dirá si la meta es realista.
- iPhone: repartirla a otras personas requiere la membresía anual de Apple.
  Mientras tanto, solo en el teléfono del autor.

## Con cuenta o sin cuenta
| Sin cuenta, siempre gratis | Con cuenta (etapa 6) |
|---|---|
| Buscar, escuchar, favoritos, cultura y **mapa** | Grabar, confirmar, votar, perfil y estrellas |

El mapa se queda libre: es lo que más distingue a la app, no tiene costo de
servidor y es lo que anima a colaborar.

## Lo que no puede esperar al final
- **Consentimiento:** desde la primera grabación de un familiar.
- **Respaldo de audios originales:** dos copias, fuera de GitHub. Hoy no existe.
- **Política de privacidad:** Google la pide, con el formulario de seguridad de los
  datos, desde la prueba cerrada, aunque la app no recopile nada. Sin cuentas es
  un texto corto. Las cuentas y las voces exigen uno más completo.
- **Identificador de la app:** definirlo antes de subirla por primera vez a Play;
  después no se puede cambiar. Hoy es com.example, que solo sirve para pruebas.
- **Llave de firma:** crearla y respaldarla fuera del repositorio.
- **Correo del proyecto:** Google lo muestra al público; conviene uno propio.
- **Fuentes:** retirar Lathrop o tener su permiso antes de la prueba cerrada.
- **Borrado de cuenta:** cuando existan cuentas, desde la app y desde una web.

Fuentes: https://support.google.com/googleplay/android-developer/answer/9845334
(pruebas), 14151465 (12 personas), 10787469 (datos) y 13327111 (borrado).
