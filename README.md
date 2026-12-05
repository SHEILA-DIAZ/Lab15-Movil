# Laboratorio 15 · Programación en Móviles Avanzados

Dos aplicaciones iOS de Tecsup en SwiftUI, con servicios separados para Firebase Authentication, Cloud Firestore, notificaciones y OpenWebUI.

| Proyecto Xcode | Esquema | Bundle ID | Alcance |
| --- | --- | --- | --- |
| `DocenteHub/DocenteHub.xcodeproj` | `DocenteHub` | `pe.edu.tecsup.dma.DocenteHubPC` | Google Sign-In, directorio, consultas de docentes y horarios con Gemma |
| `Guia/Lab14IntroFirebase.xcodeproj` | `Lab14IntroFirebase` | `pe.edu.tecsup.dma.Lab14IntroFirebase` | Chat de Lab14, perfiles, notificaciones y consultas de publicaciones |

Los dos proyectos requieren iOS 17 o posterior y usan Firebase iOS 12.14.0 mediante Swift Package Manager. DocenteHub añade el paquete GoogleSignIn. La guía añade FirebaseMessaging y usa UserNotifications. Se conserva el chat de Lab14 a partir de `cd712da`.

## Firebase y ejecución

1. En Firebase Console registra cada app Apple con el identificador exacto de la tabla. Usa proyectos de laboratorio separados para aplicar el archivo `firestore.rules` de cada carpeta. Si se usa un solo proyecto Firebase, integra las reglas de ambas aplicaciones antes de publicarlas.
2. En Authentication habilita **Google** para DocenteHub y **Email/Password** para la guía. Crea una base Cloud Firestore para conectar cada app a su backend.
3. Guarda el `GoogleService-Info.plist` de cada app en `DocenteHub/DocenteHub/` o `Guia/Lab14IntroFirebase/`, respectivamente. Los archivos se incluyen como recursos locales del target y Git los excluye.
4. Copia `DocenteHub/Google.local.xcconfig.example` a `DocenteHub/Google.local.xcconfig` y asigna a `GOOGLE_REVERSED_CLIENT_ID` el valor `REVERSED_CLIENT_ID` del plist de DocenteHub. Google Sign-In utiliza ese esquema para devolver el control a la app.
5. Abre cada proyecto con Xcode, resuelve las dependencias y ejecuta en un simulador iPhone 17 Pro si está disponible.

```bash
xcodebuild -list -project DocenteHub/DocenteHub.xcodeproj
xcodebuild -project DocenteHub/DocenteHub.xcodeproj -scheme DocenteHub -destination 'generic/platform=iOS Simulator' build
xcodebuild -list -project Guia/Lab14IntroFirebase.xcodeproj
xcodebuild -project Guia/Lab14IntroFirebase.xcodeproj -scheme Lab14IntroFirebase -destination 'generic/platform=iOS Simulator' build
```

## DocenteHub

`GoogleAccessView` sigue el estado de sesión de Firebase y ofrece cierre de sesión en Firebase y Google. `TeacherDirectoryView` valida el registro, consulta el servidor, permite revisar el detalle de cada docente y muestra estados de carga, error y lista vacía. `TeacherService` ejecuta `WHERE department == …` y `ORDER BY createdAt DESC LIMIT 5` en Firestore.

Para probar ambos filtros desde la app, registra los siguientes datos ficticios en el orden de la tabla. La consulta por `Sistemas` debe devolver tres coincidencias y recientes debe mostrar cinco registros, empezando por Docente F en una base limpia.

| Nombre | Correo | Departamento | Oficina |
| --- | --- | --- | --- |
| Docente A | docente-a@example.com | Sistemas | A-101 |
| Docente B | docente-b@example.com | Diseño | B-102 |
| Docente C | docente-c@example.com | Sistemas | A-103 |
| Docente D | docente-d@example.com | Electrónica | C-104 |
| Docente E | docente-e@example.com | Diseño | B-105 |
| Docente F | docente-f@example.com | Sistemas | A-106 |

`AIService` usa URLSession y Codable para enviar `POST /api/chat/completions` y muestra en `ScheduleView` el resultado del servidor o el error correspondiente. Copia `DocenteHub/OpenWebUI.plist.example` a `DocenteHub/DocenteHub/OpenWebUI.plist` y configura `baseURL` (dirección real con puerto y sin el sufijo de la API), `model` (ID exacto del modelo) y `apiKey` (token de prueba). Usa HTTPS cuando esté disponible. Si el servidor del docente solo ofrece HTTP, la ejecución puede requerir una excepción ATS específica para esa dirección y un permiso de red local según el destino. Mantén el plist y las compilaciones que incluyan el token en un entorno local. Un binario distribuido expone cualquier clave incorporada en su paquete.

### Conclusiones

1. Las marcas de tiempo de Firestore permiten ordenar los registros por fecha de creación desde el servidor. Los filtros y el límite reducen la cantidad de documentos que la aplicación debe recibir y presentar.
2. El directorio conserva únicamente los datos del docente. La consulta de horarios se envía a Gemma mediante OpenWebUI, de modo que el origen de esa información se configura por separado.

## Actividades de la guía

- **Perfil.** Desde el menú de mensajes, abre **Mi perfil**. El documento `users/{uid}` conserva nombre, apellido, correo y contador. El chat escribe cada mensaje y aplica `FieldValue.increment` al perfil en la misma transacción. La edición del perfil conserva el contador.
- **Notificaciones.** Desde el mismo menú, solicita permiso e ingresa título, subtítulo y cuerpo. `NotificationService` programa una notificación local y `AppDelegate` permite el banner en primer plano. El proyecto deja configurados FirebaseMessaging, Push Notifications y Background Modes. La prueba remota requiere firma, configuración APNs y credenciales propias. El laboratorio indica omitir campañas de Firebase Console.
- **Consultas.** **Add Sample Data** escribe ocho documentos por ID fijo en un lote. En una colección limpia, Swift devuelve cuatro resultados, `likes > 10` devuelve cuatro, **Todos los posts** devuelve ocho y los límites devuelven tres y cinco. Los cinco más populares deben aparecer con 32, 20, 15, 11 y 10 likes.

## Verificación y evidencias

El [informe detallado](docs/evidencias/informe-detallado.md) describe las funcionalidades de ambas aplicaciones y el estado de cada captura. La [carpeta de evidencias](docs/evidencias) conserva las capturas de arranque y los registros de prueba. La revisión local en Windows validó la sintaxis Swift y la estructura de los proyectos y plists. La compilación y el arranque en iOS se comprueban mediante [GitHub Actions](https://github.com/SHEILA-DIAZ/Lab15-Movil/actions/workflows/ios.yml). El emulador de Firestore confirmó las consultas de ambos bloques, la carga repetible de datos y el contador de mensajes. Para validar los flujos conectados hacen falta los archivos locales de Firebase, una cuenta de prueba y, para Gemma, la configuración del servidor del docente.

[Práctica evaluada del docente](https://github.com/jgomezz/apple_lab15_pract_Firebase_Advanced) · [Repositorio base Lab14](https://github.com/SHEILA-DIAZ/Lab14-movil) · [Guía de entrega](https://docs.google.com/document/d/1mdoXd1YMSIVPJqGKvDRUTRDp_UAPtV4k/edit)
El [informe ilustrado por funcionalidad](docs/evidencias/informe-detallado.md) incluye cinco capturas del simulador (dos arranques y tres formularios) y treinta y siete vistas ilustrativas elaboradas a partir del código.
