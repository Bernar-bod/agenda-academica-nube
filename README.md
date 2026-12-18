# Agenda Académica en la nube — Actividad Formativa #1

Aplicación móvil Flutter que gestiona tareas académicas en **Cloud Firestore** con
**Firebase Authentication** y **reglas de seguridad**. Cada estudiante ve y modifica
únicamente sus propias tareas, y puede seguir creando tareas sin conexión: los cambios
se guardan en la caché local y se sincronizan al recuperar la red.

> **Enlace del repositorio:** `https://github.com/TU-USUARIO/agenda-academica-nube`
> (reemplázalo por tu URL real; el presentador debe pegarlo también en el `.pptx`).

## Contenido

| Ruta | Descripción |
| --- | --- |
| `lib/main.dart` | Inicialización de Firebase y caché offline de Firestore |
| `lib/app.dart` | Router (go_router) con guardia de autenticación |
| `lib/app/providers.dart` | Providers de Riverpod (auth, tareas, conectividad) |
| `lib/core/` | Tema, validaciones y banner de conectividad |
| `lib/features/auth/` | Repositorio y pantalla de inicio de sesión |
| `lib/features/tasks/` | Modelo `Task`, repositorio Firestore, listado y formulario |
| `firestore.rules` | Autorización y validación **en el servidor** |
| `test/` | Pruebas unitarias y de widgets (15 pruebas) |
| `test/rules/` | Pruebas de reglas con el emulador de Firebase |
| `EVIDENCIAS.md` | Matriz para registrar el resultado real de las 6 pruebas |
| `presentacion/` | Generador del archivo `.pptx` |

## Modelo de datos

Colección `tasks/{taskId}`:

| Campo | Tipo | Propósito |
| --- | --- | --- |
| `id` | string | Identificador (mismo valor que el ID del documento) |
| `ownerId` | string | UID del usuario propietario |
| `title` | string | Título de la actividad (1–120 caracteres, recortado) |
| `status` | string | `pending` / `complete` |
| `dueDate` | timestamp | Fecha límite |
| `createdAt` / `updatedAt` | timestamp | Trazabilidad y control de cambios |

Colección opcional `users/{uid}` para el perfil. Las reglas exigen
`ownerId == request.auth.uid` para leer, crear, actualizar y borrar; `ownerId` e `id`
son inmutables en una actualización. Cualquier otra colección queda cerrada.

## Puesta en marcha (sin credenciales secretas en el repo)

1. Crea un proyecto en [Firebase Console](https://console.firebase.google.com/).
2. Activa **Authentication → Sign-in method → Correo electrónico/contraseña**.
3. Crea la base de datos **Cloud Firestore** y publica las reglas:

   ```bash
   npm install
   npx firebase deploy --only firestore:rules --project TU-PROYECTO-FIREBASE
   ```

   También puedes copiar `firestore.rules` en la pestaña *Rules* de la consola.
4. En **Authentication → Users**, crea dos cuentas de prueba:
   `estudianteA@ejemplo.com` y `estudianteB@ejemplo.com` (contraseña de al menos 6 caracteres).
5. Edita `.firebaserc` con el ID de tu proyecto.
6. Ejecuta la app inyectando la configuración **pública** de Firebase con `dart-define`:

   ```bash
   flutter run \
     --dart-define=FIREBASE_API_KEY=TU_API_KEY \
     --dart-define=FIREBASE_APP_ID=TU_APP_ID \
     --dart-define=FIREBASE_WEB_APP_ID=TU_WEB_APP_ID \
     --dart-define=FIREBASE_IOS_APP_ID=TU_IOS_APP_ID \
     --dart-define=FIREBASE_IOS_CLIENT_ID=TU_IOS_CLIENT_ID \
     --dart-define=FIREBASE_PROJECT_ID=TU_PROYECTO \
     --dart-define=FIREBASE_MESSENGER_SENDER_ID=TU_SENDER_ID \
     --dart-define=FIREBASE_STORAGE_BUCKET=TU_BUCKET.appspot.com \
     --dart-define=FIREBASE_AUTH_DOMAIN=TU_PROYECTO.firebaseapp.com
   ```

   En Android coloca además `google-services.json` en `android/app/`; en iOS,
   `GoogleService-Info.plist` en `ios/Runner/` y añádelo al target en Xcode.
   Alternativamente ejecuta `flutterfire configure`: genera los archivos nativos y
   reemplaza `lib/firebase_options.dart`. Estos valores de cliente **no son secretos**;
   lo que nunca debe subirse es una clave de cuenta de servicio ni contraseñas reales.

## Conectividad

`main.dart` activa `FirebaseFirestore.instance.settings` con
`persistenceEnabled: true`. Por eso:

- Con **modo avión** se pueden seguir creando tareas: la escritura entra en la cola local.
- El banner avisa que no hay red y, tras reconectar, que hay escrituras pendientes.
- Al volver la red se llama a `waitForPendingWrites()` para esperar la confirmación.
- La sesión de Firebase Auth persiste entre aperturas de la app.

## Comandos de verificación

```bash
flutter analyze
flutter test
npm install && npm run test:rules   # usa el emulador; requiere Java
```

## Seguridad

- La ocultación de controles en la UI **no** protege los datos: la autorización está en
  `firestore.rules` y se comprueba con `test/rules/`.
- Las reglas validan tipo y longitud del título, estados permitidos y tipos de fecha.
- La consulta del cliente filtra por `ownerId`, requisito de las reglas de lectura.
- Sin secretos: la configuración se inyecta por `dart-define` y los archivos nativos de
  configuración se ignoran en Git.

## Entregables de la actividad

- Presentación: `presentacion/Agenda_Academica_Nube.pptx` (generada con
  `python presentacion/generar_presentacion.py`).
- Repositorio: este directorio inicializado con Git; subir al enlace indicado arriba.
- Evidencias reales: completar `EVIDENCIAS.md` y guardar capturas en `evidencias/`.
