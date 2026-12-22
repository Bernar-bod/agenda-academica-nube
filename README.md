# Agenda Académica en la nube — Actividad Formativa #1

Aplicación móvil Flutter que gestiona tareas académicas en **Cloud Firestore** con
**Firebase Authentication** y **reglas de seguridad**. Cada estudiante ve y modifica
únicamente sus propias tareas, y puede seguir creando tareas sin conexión: los cambios
se guardan en la caché local y se sincronizan al recuperar la red.

> **Repositorio:** https://github.com/Bernar-bod/agenda-academica-nube  
> **Proyecto Firebase:** `agenda-academica-yaguard` (región `europe-west1`)  
> **Consola:** https://console.firebase.google.com/project/agenda-academica-yaguard/overview

## Contenido

| Ruta | Descripción |
| --- | --- |
| `lib/main.dart` | Inicialización de Firebase y caché offline de Firestore |
| `lib/app.dart` | Router (go_router) con guardia de autenticación |
| `lib/app/providers.dart` | Providers de Riverpod (auth, tareas, conectividad) |
| `lib/core/` | Tema, validaciones y banner de conectividad |
| `lib/features/auth/` | Repositorio y pantalla de inicio de sesión |
| `lib/features/tasks/` | Modelo `Task`, repositorio Firestore, listado y formulario |
| `lib/firebase_options.dart` | Config pública del proyecto (sin secretos) |
| `firestore.rules` | Autorización y validación **en el servidor** |
| `test/` | Pruebas unitarias y de widgets (17 pruebas, incluida conectividad) |
| `test/rules/` | Pruebas de reglas con el emulador de Firebase |
| `EVIDENCIAS.md` | Matriz con el resultado real de las 5 pruebas y sus capturas en `evidencias/` |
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

## Proyecto Firebase ya configurado

El proyecto `agenda-academica-yaguard` ya fue creado con:

- Apps registradas: **Web**, **Android** (`com.ejemplo.agenda_academica`) e **iOS**
  (`com.ejemplo.agendaAcademica`).
- Base de datos **Cloud Firestore** en `europe-west1`, con `firestore.rules` y
  `firestore.indexes.json` desplegados.
- Proveedor **Correo electrónico/contraseña** activado en Authentication.
- Cuentas de prueba:

  | Cuenta | Correo | Contraseña |
  | --- | --- | --- |
  | Estudiante A | `estudianteA@ejemplo.com` | `Agenda2026!` |
  | Estudiante B | `estudianteB@ejemplo.com` | `Agenda2026!` |

> Las contraseñas son solo de cuentas de prueba de la actividad, no secretos de producción.

## Ejecutar la app

La configuración pública de Firebase ya está en `lib/firebase_options.dart`, así que no
hace falta pasar `dart-define` para usar el proyecto real:

```bash
flutter pub get
flutter run -d chrome
```

También puedes ejecutar en Windows o en un dispositivo Android conectado:

```bash
flutter run -d windows
flutter run
```

Si quieres apuntar a otro proyecto, sobreescribe los valores con `dart-define`:

```bash
flutter run -d chrome \
  --dart-define=FIREBASE_API_KEY=TU_API_KEY \
  --dart-define=FIREBASE_APP_ID=TU_APP_ID \
  --dart-define=FIREBASE_WEB_APP_ID=TU_WEB_APP_ID \
  --dart-define=FIREBASE_IOS_APP_ID=TU_IOS_APP_ID \
  --dart-define=FIREBASE_PROJECT_ID=TU_PROYECTO \
  --dart-define=FIREBASE_MESSENGER_SENDER_ID=TU_SENDER_ID \
  --dart-define=FIREBASE_STORAGE_BUCKET=TU_BUCKET.appspot.com \
  --dart-define=FIREBASE_AUTH_DOMAIN=TU_PROYECTO.firebaseapp.com
```

Los valores de configuración de un cliente Firebase **no son secretos**. Lo que nunca
debe subirse es una clave de cuenta de servicio ni contraseñas reales. Por eso los
archivos nativos (`google-services.json`, `GoogleService-Info.plist`) están ignorados
en Git; la app usa las opciones pasadas desde Dart.

## Conectividad

`main.dart` activa `FirebaseFirestore.instance.settings` con
`persistenceEnabled: true`. Por eso:

- Con **modo avión** se pueden seguir creando tareas: la escritura entra en la cola local.
- El banner avisa que no hay red y, tras reconectar, que hay escrituras pendientes.
- Al volver la red se llama a `waitForPendingWrites()` para esperar la confirmación.
- La sesión de Firebase Auth persiste entre aperturas de la app.

## Modo pruebas con emuladores (sin proyecto real)

```bash
npx firebase emulators:start --only auth,firestore --project demo
flutter run -d chrome \
  --dart-define=USE_EMULATOR=true \
  --dart-define=FIREBASE_PROJECT_ID=demo-agenda \
  --dart-define=FIREBASE_API_KEY=demo-api-key \
  --dart-define=FIREBASE_APP_ID=1:123:web:abc \
  --dart-define=FIREBASE_MESSENGER_SENDER_ID=123456789 \
  --dart-define=FIREBASE_STORAGE_BUCKET=demo-agenda.appspot.com
```

En la UI del emulador (`http://127.0.0.1:8086`) puedes crear usuarios y ver los
documentos escritos, sin tocar el proyecto real.

## Comandos de verificación

```bash
flutter analyze
flutter test
npm install && npm run test:rules   # usa el emulador; requiere Java
```

En esta máquina, el `java.exe` del PATH es un atajo roto; antes de correr las
pruebas de reglas usa:

```powershell
$env:JAVA_HOME = 'C:\Program Files\Java\jdk-21'
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"
```

## Seguridad

- La ocultación de controles en la UI **no** protege los datos: la autorización está en
  `firestore.rules` y se comprueba con `test/rules/`.
- Las reglas validan tipo y longitud del título, estados permitidos y tipos de fecha.
- La consulta del cliente filtra por `ownerId`, requisito de las reglas de lectura.
- Sin secretos: la configuración es pública/inyectable y los archivos nativos de
  configuración se ignoran en Git.

## Entregables de la actividad

- Presentación: `presentacion/Agenda_Academica_Nube.pptx` (generada con
  `python presentacion/generar_presentacion.py`).
- Repositorio: este directorio ya está subido al enlace indicado arriba.
- Evidencias reales: completar `EVIDENCIAS.md` y guardar capturas en `evidencias/`.
