# Registro de evidencias (resultado real)

> Instrucción del enunciado: registren el **resultado real**, no solo el esperado.
> Si una prueba falla, expliquen la causa y propongan una corrección.
> Guarda las capturas en la carpeta `evidencias/` (por ejemplo `evidencias/01_crear_A.png`).

| # | Prueba | Pasos | Resultado esperado | Resultado real | Evidencia | Causa / corrección si falló |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Crear una tarea con la cuenta A | Ingresar como A, pulse `+`, escriba título, elija fecha y guarde | Se guarda y aparece en su listado | Pendiente de ejecutar | Pendiente | — |
| 2 | Consultar desde la cuenta B | Cerrar sesión, entrar como B y observar el listado | No permite acceder a las tareas de A | Pendiente de ejecutar | Pendiente | — |
| 3 | Enviar un título vacío | En el formulario, dejar el título en blanco y guardar | Rechaza el dato con un mensaje claro | Pendiente de ejecutar | Pendiente | — |
| 4 | Activar modo avión | Activar modo avión y crear una tarea | Avisa de la desconexión, no se cierra y sigue guardando | Pendiente de ejecutar | Pendiente | — |
| 5 | Recuperar la conexión | Desactivar modo avión y esperar | Sincroniza con Firestore y quita el aviso de pendientes | Pendiente de ejecutar | Pendiente | — |
| 6 | Cerrar y abrir la aplicación | Cerrar la app completamente y volver a abrir | Recupera las tareas persistidas | Pendiente de ejecutar | Pendiente | — |

## Pruebas automatizadas ya ejecutadas

| Prueba | Resultado |
| --- | --- |
| `flutter analyze` | Sin errores |
| `flutter test` (17 pruebas: validaciones, modelo, login, listado, formulario, conectividad) | 17/17 pasan |
| Pruebas de reglas con emulador (`npm run test:rules`, Java 21) | 10/10 pasan |

## Plantilla de incidencia

- **Prueba afectada:**
- **Resultado observado:**
- **Causa probable:**
- **Corrección propuesta:**
- **Resultado tras la corrección:**
