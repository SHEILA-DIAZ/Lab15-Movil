# Evidencias por funcionalidad

Cinco capturas muestran dos arranques y tres formularios en el simulador de iPhone 17 Pro en macOS. Las demás imágenes ilustran el código. Las verificaciones con Firestore Emulator ejecutaron las reglas y las operaciones contra el servidor local con datos ficticios. Los estados de captura identifican los recorridos que requieren Firebase, una sesión autorizada o el servidor del docente.

## 8.1. Aplicación Firebase Advanced

### 8.1.1. Autenticación

#### 8.1.1.1. Pantalla de inicio de sesión

La vista AuthView presenta los campos de correo y contraseña y las acciones para registrar una cuenta o acceder. En la captura se observa la pantalla inicial, incluida la indicación del archivo de Firebase faltante.

![Pantalla de inicio de sesión](guia-laboratorio/pantalla-inicial-sin-configuracion.png)

#### 8.1.1.2. Inicio de sesión exitoso

Firebase Authentication valida las credenciales mediante signIn(withEmail:password:). AuthStateDidChangeListener observa el UID y cambia la vista raíz a MessagesView. Queda por capturar la transición con una cuenta de prueba y comprobar el acceso al volver a abrir la app.

![Vista ilustrativa basada en el código](ilustraciones/figura-02.png)

### 8.1.2. Gestión de perfiles

#### 8.1.2.1. Creación del perfil

UserProfileView presenta el formulario y UserProfileService guarda el documento en users/{uid}. La transacción inicializa messageCount en cero cuando el documento se crea explícitamente. Queda por capturar el formulario y la confirmación desde SwiftUI.

![Vista ilustrativa basada en el código](ilustraciones/figura-03.png)

#### 8.1.2.2. Registro de nombre y apellido

El formulario recorta espacios y exige ambos campos. El servicio guarda displayName y lastName junto al correo de la sesión. El emulador confirmó la escritura de ambos campos. Falta la captura del registro desde iOS.

![Vista ilustrativa basada en el código](ilustraciones/figura-04.png)

#### 8.1.2.3. Visualización del perfil completo

La vista solicita el documento al servidor y presenta una inicial, el nombre completo, el correo y el contador. La captura pendiente debe mostrar los cuatro elementos para el mismo UID.

![Vista ilustrativa basada en el código](ilustraciones/figura-05.png)

#### 8.1.2.4. Edición del perfil

La actualización combina los campos de identidad con el documento existente, conservando el contador. El emulador comprobó que actualizar nombre y apellido mantuvo el contador en dos. Falta la captura de la edición desde la aplicación.

![Vista ilustrativa basada en el código](ilustraciones/figura-06.png)

#### 8.1.2.5. Datos del perfil en Firestore

El documento se identifica por UID y las reglas limitan la lectura al propietario autenticado. El emulador comprobó la lectura del perfil y el rechazo del acceso anónimo. Queda por capturar el documento en la consola del proyecto configurado.

![Vista ilustrativa basada en el código](ilustraciones/figura-07.png)

### 8.1.3. Gestión de mensajes

#### 8.1.3.1. Pantalla principal de mensajes

MessagesView muestra los mensajes a partir de un listener de Firestore ordenado por timestamp y limitado a los cien más recientes. La pantalla también ofrece el menú de perfil, notificaciones y consultas. Falta capturar la vista después de acceder.

![Vista ilustrativa basada en el código](ilustraciones/figura-08.png)

#### 8.1.3.2. Contador antes de enviar

La lectura de users/{uid} establece la línea base. En la prueba del emulador el perfil comenzó con cero mensajes. Queda por fotografiar el valor inicial en SwiftUI.

![Vista ilustrativa basada en el código](ilustraciones/figura-09.png)

#### 8.1.3.3. Envío de un nuevo mensaje

DatabaseService valida la sesión y escribe texto, UID, correo y marca de tiempo del servidor. El emulador procesó dos escrituras concurrentes. Falta capturar un envío confirmado en la conversación del simulador.

![Vista ilustrativa basada en el código](ilustraciones/figura-10.png)

#### 8.1.3.4. Incremento del contador

La transacción escribe el mensaje y aplica FieldValue.increment al perfil. El emulador comprobó un aumento de cero a dos tras dos envíos y que un envío rechazado conservó el valor. Falta capturar el contador después de enviar desde iOS.

![Vista ilustrativa basada en el código](ilustraciones/figura-11.png)

### 8.1.4. Notificaciones

#### 8.1.4.1. Configuración en Xcode

El proyecto declara FirebaseMessaging, la capacidad Push Notifications, el entitlement aps-environment para dispositivo y los modos fetch y remote-notification. Los archivos de configuración se validaron y el proyecto compiló. Falta la captura de Signing & Capabilities.

![Vista ilustrativa basada en el código](ilustraciones/figura-12.png)

#### 8.1.4.2. Solicitud de permisos

NotificationService solicita permiso para alertas, insignias y sonido mediante UNUserNotificationCenter. Si el usuario lo concede, la aplicación solicita el registro para notificaciones remotas. Falta capturar el aviso del sistema iOS.

![Vista ilustrativa basada en el código](ilustraciones/figura-13.png)

#### 8.1.4.3. Formulario con subtítulo

NotificationView exige título, subtítulo y cuerpo. NotificationService asigna los tres valores a UNMutableNotificationContent, incluido content.subtitle. Falta capturar el formulario con los tres campos diligenciados.

![Formulario vacío en el simulador](guia-laboratorio/NotificationView.png)

#### 8.1.4.4. Notificación local recibida

El servicio programa una solicitud con un segundo de espera y AppDelegate permite mostrar el banner en primer plano. Falta comprobar y capturar la recepción de la notificación local. La mensajería remota requiere una verificación independiente con FCM y APNs.

![Vista ilustrativa basada en el código](ilustraciones/figura-15.png)

### 8.1.5. Consultas avanzadas de Firestore

#### 8.1.5.1. Pantalla principal de consultas

QueryTestView permite seleccionar una operación, ejecutarla y comprobar su descripción y cantidad de resultados. PostRowView muestra categoría, autor, fecha y likes. La captura muestra el selector antes de ejecutar la consulta.

![Vista aislada en el simulador](guia-laboratorio/QueryTestView.png)

#### 8.1.5.2. Carga de datos de prueba

Add Sample Data escribe ocho publicaciones ficticias mediante un lote con identificadores fijos. Dos cargas consecutivas conservaron ocho documentos en el emulador. Falta capturar el mensaje de confirmación en iOS.

![Vista ilustrativa basada en el código](ilustraciones/figura-17.png)

#### 8.1.5.3. Publicaciones de Swift

whereField filtra category por el valor swift directamente en Firestore. El emulador devolvió cuatro coincidencias. Falta capturar el resultado en QueryTestView.

![Vista ilustrativa basada en el código](ilustraciones/figura-18.png)

#### 8.1.5.4. Publicaciones con más de diez likes

whereField aplica la condición estricta likes > 10. El emulador devolvió cuatro documentos y el registro con exactamente diez likes quedó fuera. Falta capturar la consulta en iOS.

![Vista ilustrativa basada en el código](ilustraciones/figura-19.png)

#### 8.1.5.5. Publicaciones más recientes

order(by:descending:) ordena createdAt en sentido descendente. El emulador ubicó primero el documento de mayor fecha. Falta capturar el orden mostrado en SwiftUI.

![Vista ilustrativa basada en el código](ilustraciones/figura-20.png)

#### 8.1.5.6. Primeras tres publicaciones

La consulta ordena por ID de documento y aplica limit(to: 3). El emulador devolvió los tres primeros identificadores esperados. Falta capturar el conjunto limitado.

![Vista ilustrativa basada en el código](ilustraciones/figura-21.png)

#### 8.1.5.7. Todas las publicaciones

La consulta lee la colección posts completa mediante getDocuments(source: .server). En la prueba con datos de ejemplo devolvió ocho documentos. Falta capturar la lista en iOS.

![Vista ilustrativa basada en el código](ilustraciones/figura-22.png)

#### 8.1.5.8. Publicaciones ordenadas por popularidad

La consulta ordena toda la colección por likes descendentes. El emulador devolvió la secuencia 32, 20, 15, 11, 10, 8, 5 y 1. Falta capturar el orden en la aplicación.

![Vista ilustrativa basada en el código](ilustraciones/figura-23.png)

#### 8.1.5.9. Cinco publicaciones más populares

La consulta combina order(by: likes) descendente y limit(to: 5). El emulador devolvió 32, 20, 15, 11 y 10 likes. Falta capturar los cinco resultados en iOS.

![Vista ilustrativa basada en el código](ilustraciones/figura-24.png)

#### 8.1.5.10. Registros de publicaciones en Firestore

Los documentos de ejemplo contienen título, contenido, autor ficticio, categoría, likes, estado y fecha. Los IDs fijos permiten comprobar el total de ocho después de repetir la carga. Queda por capturar los registros en la consola del proyecto.

![Vista ilustrativa basada en el código](ilustraciones/figura-25.png)

## 8.2. Aplicación DocenteHub

### 8.2.1. Autenticación con Google

#### 8.2.1.1. Pantalla de inicio

GoogleAccessView presenta el acceso al directorio y a horarios. La captura muestra el estado de arranque en iPhone 17 Pro cuando falta la configuración de Firebase del target.

![Pantalla de inicio](docentehub/pantalla-inicial-sin-configuracion.png)

#### 8.2.1.2. Inicio de sesión con Google

Google Sign-In abre el flujo OAuth con el client ID de Firebase y devuelve el control mediante el esquema REVERSED_CLIENT_ID. Queda por capturar la pantalla de selección de cuenta.

![Vista ilustrativa basada en el código](ilustraciones/figura-27.png)

#### 8.2.1.3. Autenticación exitosa

El token de identidad y el token de acceso de Google se convierten en una credencial de Firebase. El observador de autenticación muestra el directorio al recibir un usuario válido. Falta capturar el acceso exitoso con Gmail.

![Vista ilustrativa basada en el código](ilustraciones/figura-28.png)

#### 8.2.1.4. Pantalla principal

El directorio autenticado muestra el correo de la sesión, el registro de docentes, los controles de consulta y el acceso a horarios. Queda por capturar esas secciones con una sesión válida.

![Vista ilustrativa basada en el código](ilustraciones/figura-29.png)

#### 8.2.1.5. Cierre de sesión

La acción ejecuta el cierre en Firebase Authentication y en Google Sign-In. El observador debe devolver al usuario a la pantalla de acceso. Esta transición queda pendiente de captura.

![Vista ilustrativa basada en el código](ilustraciones/figura-30.png)

### 8.2.2. Registro y listado de docentes

#### 8.2.2.1. Formulario de registro

La vista SwiftUI recoge nombre completo, correo, departamento y oficina. Antes de guardar, normaliza los campos y valida formatos y longitudes. Falta capturar el formulario completo en el simulador.

![Vista ilustrativa basada en el código](ilustraciones/figura-31.png)

#### 8.2.2.2. Registro exitoso de un docente

TeacherService codifica Teacher y escribe en la colección teachers. Firestore asigna createdAt en el servidor. En el emulador se escribieron seis docentes ficticios. Falta capturar la confirmación desde iOS.

![Vista ilustrativa basada en el código](ilustraciones/figura-32.png)

#### 8.2.2.3. Listado de docentes

El servicio obtiene los documentos desde el servidor y la vista muestra el nombre y departamento de cada docente, además de estados de carga y lista vacía. Falta capturar el listado desde la app autenticada.

![Vista ilustrativa basada en el código](ilustraciones/figura-33.png)

#### 8.2.2.4. Detalle del docente

Cada fila abre una vista con el correo, departamento y oficina del docente seleccionado. Queda por capturar el detalle de un registro de prueba.

![Vista ilustrativa basada en el código](ilustraciones/figura-34.png)

#### 8.2.2.5. Registros de docentes en Firestore

Las reglas admiten los cuatro campos del docente y la fecha creada en el servidor. El emulador rechazó una escritura con campos inválidos. Falta capturar los documentos del proyecto Cloud Firestore en la consola.

![Vista ilustrativa basada en el código](ilustraciones/figura-35.png)

### 8.2.3. Consultas de Firestore

#### 8.2.3.1. Consulta por departamento

El usuario escribe un departamento y activa el filtro. TeacherService ejecuta whereField con comparación exacta sobre department. Falta capturar el control con el valor ingresado.

![Vista ilustrativa basada en el código](ilustraciones/figura-36.png)

#### 8.2.3.2. Resultados por departamento

El emulador devolvió tres coincidencias para Sistemas entre seis docentes. Falta capturar la lista filtrada en el simulador iOS.

![Vista ilustrativa basada en el código](ilustraciones/figura-37.png)

#### 8.2.3.3. Consulta de docentes recientes

El botón aplica orden descendente por createdAt y limita la consulta a cinco documentos en el servidor. Queda por capturar la operación desde el directorio.

![Vista ilustrativa basada en el código](ilustraciones/figura-38.png)

#### 8.2.3.4. Resultados de docentes recientes

El emulador devolvió cinco docentes en orden descendente por fecha. Falta capturar el resultado en la interfaz SwiftUI.

![Vista ilustrativa basada en el código](ilustraciones/figura-39.png)

### 8.2.4. Integración con inteligencia artificial

#### 8.2.4.1. Interfaz de consulta de horarios

ScheduleView contiene un campo multilineal, el botón de consulta y estados de carga, error y respuesta. La interfaz se abre desde el directorio autenticado. La captura muestra el formulario abierto de forma aislada en el simulador.

![Vista aislada en el simulador](docentehub/ScheduleView.png)

#### 8.2.4.2. Ingreso de una pregunta

La vista recorta espacios, evita consultas vacías y entrega el texto a AIService. El servicio codifica la pregunta en JSON para POST /api/chat/completions. Falta capturar una pregunta ingresada desde iOS.

![Vista ilustrativa basada en el código](ilustraciones/figura-41.png)

#### 8.2.4.3. Respuesta de Gemma

AIService interpreta la respuesta JSON de OpenWebUI y presenta el contenido recibido o un error de conexión, autorización o formato. La prueba permanece pendiente hasta disponer de la dirección, el identificador del modelo y una credencial válida.

![Vista ilustrativa basada en el código](ilustraciones/figura-42.png)

## 8.3. Evidencias de compilación y ejecución

Ambos proyectos obtuvieron `BUILD SUCCEEDED` con Xcode 26.6 y se abrieron en el iPhone 17 Pro. Los trabajos y sus capturas se enlazan desde el [registro de evidencias](README.md). La compilación de DocenteHub corresponde a la revisión `5d56653`. Consulta el registro para conocer el estado de la revisión posterior.

## 8.4. Control de versiones y commits en GitHub

El desarrollo y las evidencias se publicaron en la rama `main` mediante commits progresivos. [Historial de commits](https://github.com/SHEILA-DIAZ/Lab15-Movil/commits/main/)
