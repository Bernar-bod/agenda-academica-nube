# Registro de evidencias (resultado real)

> Instrucción del enunciado: registren el **resultado real**, no solo el esperado.
> Si una prueba falla, expliquen la causa y propongan una corrección.
> Las capturas están en la carpeta `evidencias/`.

| # | Prueba | Pasos | Resultado esperado | Resultado real | Evidencia | Causa / corrección si falló |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Crear una tarea con la cuenta A | Ingresar como A, pulsar `+`, escribir título, elegir fecha y guardar | Se guarda y aparece en su listado | Correcto: la tarea se creó y aparece en el listado de A | `evidencias/cap de tareas estudiante A.jpg` | — |
| 2 | Consultar desde la cuenta B | Cerrar sesión, entrar como B y observar el listado | No permite acceder a las tareas de A | Correcto: B solo ve sus propias tareas, sin acceso a las de A | `evidencias/cap tareas estudiante B.jpg`, `evidencias/cap de tarea guardada sin conexion est B.jpg` | — |
| 3 | Enviar un título vacío | En el formulario, dejar el título en blanco y guardar | Rechaza el dato con un mensaje claro | Correcto: el formulario rechaza el título vacío y muestra el mensaje de validación | `evidencias/cap de titulo en blanco.jpg` | — |
| 4 | Activar modo avión | Activar modo avión y crear una tarea | Avisa de la desconexión, no se cierra y sigue guardando | Correcto: el banner avisa de la falta de conexión y la tarea se guarda localmente sin cerrar la app | `evidencias/cap mensaje que aun sin conexion puedes guardar tareas.jpg`, `evidencias/cap de tarea guardada sin conexion est A.jpg` | — |
| 5 | Recuperar la conexión | Desactivar modo avión y esperar | Sincroniza con Firestore y quita el aviso | Correcto: se muestra el aviso de cambios por sincronizar y la tarea se confirma en Firestore al recuperar la red | `evidencias/cap de mensaje de cambios por sincronizar.jpg` | — |

## Pruebas automatizadas ya ejecutadas

| Prueba | Resultado |
| --- | --- |
| `flutter analyze` | Sin errores |
| `flutter test` (17 pruebas: validaciones, modelo, login, listado, formulario, conectividad) | 17/17 pasan |
| Pruebas de reglas con emulador (`npm run test:rules`, Java 21) | 10/10 pasan |

## Verificación real en `agenda-academica-yaguard` (18/12/2026)

Ejecutada con las credenciales reales de las cuentas de prueba contra Firestore:

| Acción | Resultado real |
| --- | --- |
| Iniciar sesión como estudiante A | Correcto (`FS1DQLgFzMSfCM8MDfIC5KA1eBl2`) |
| Iniciar sesión como estudiante B | Correcto (`Qtk3iFaut3hEOk7ljEOlP0MSZPF3`) |
| A crea `tasks/verificacion-reglas` con su `ownerId` | Correcto |
| A lee su propio documento | Correcto |
| B intenta leer el documento de A | **Rechazado por el servidor (HTTP 403)** |
| A elimina el documento de prueba | Correcto |

Conclusión: las reglas publicadas funcionan en el proyecto real, no solo en el
emulador. El documento de prueba se borró después de la verificación.
