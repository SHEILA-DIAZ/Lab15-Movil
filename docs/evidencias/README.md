# Evidencias del Laboratorio 15

| Carpeta | Pruebas funcionales previstas |
| --- | --- |
| [DocenteHub](docentehub/) | Acceso y cierre de sesión con Google, formulario, listado, documentos en Firestore, filtro por departamento, consulta de recientes y respuesta de Gemma. |
| [Guía de laboratorio](guia-laboratorio/) | Sesión, perfil y apellido, contador antes y después del envío, perfil en Firestore, capabilities, permiso y notificación local con subtítulo, publicaciones y siete consultas. |

Estado de la revisión local. Swift 6.4 aceptó la sintaxis de ambos proyectos. `plutil` aceptó ambos archivos `project.pbxproj`, ambos archivos Info.plist y el archivo de entitlements. El análisis de tipos local de AIService en Windows se interrumpió por falta de encabezados del toolchain de C. Los resultados de compilación y de arranque se publican en [GitHub Actions](https://github.com/SHEILA-DIAZ/Lab15-Movil/actions/workflows/ios.yml).

Una captura de arranque sin credenciales documenta el inicio del binario. Las pruebas de Google, Firestore, notificaciones locales en la app y OpenWebUI requieren configuración y ejecución funcional.
## Firestore Emulator

Pruebas ejecutadas con Firestore Emulator v1.19.8 y las reglas de cada proyecto, en una base local descartable y con cuentas ficticias. El proceso finalizó con código 0.

| Bloque | Resultado observado |
| --- | --- |
| DocenteHub | Se registraron seis docentes. El filtro Sistemas devolvió tres y el orden descendente devolvió los cinco más recientes. Se rechazaron el acceso anónimo y una escritura con campos inválidos. |
| Perfil y mensajería | Dos envíos concurrentes elevaron el contador de 0 a 2. Editar nombre y apellido conservó el recuento. Un mensaje rechazado y un intento de reiniciar el contador no alteraron el perfil. |
| Consultas de la guía | Pasaron las siete consultas. Dos cargas consecutivas conservaron ocho publicaciones. El top cinco devolvió 32, 20, 15, 11 y 10 likes. |

Se ejercitaron las reglas y las operaciones contra el emulador usando el SDK de Firebase para JavaScript. Quedan pendientes la ejecución de los mismos recorridos desde SwiftUI y la comprobación con una base Cloud Firestore configurada para las apps.
## Compilación iOS

| Proyecto | Compilación | Evidencia |
| --- | --- | --- |
| DocenteHub | Xcode 26.6, `BUILD SUCCEEDED` | [Trabajo de GitHub Actions](https://github.com/SHEILA-DIAZ/Lab15-Movil/actions/runs/47395673488/job/145260446455) · [Pantalla inicial](docentehub/pantalla-inicial-sin-configuracion.png) |
| Guía | Xcode 26.6, BUILD SUCCEEDED | [Trabajo de GitHub Actions](https://github.com/SHEILA-DIAZ/Lab15-Movil/actions/runs/47396064566/job/145261782836) · [Pantalla inicial](guia-laboratorio/pantalla-inicial-sin-configuracion.png) |

Las capturas se tomaron al abrir las dos aplicaciones en un iPhone 17 Pro sin configuración de Firebase.

### Formularios en el simulador

En la [ejecución de macOS](https://github.com/SHEILA-DIAZ/Lab15-Movil/actions/runs/47453334933), el flujo compila una copia temporal de la aplicación con la vista seleccionada como pantalla inicial. Xcode usa el archivo SwiftUI original de cada formulario. El simulador abre la aplicación y guarda la imagen mediante `xcrun simctl io screenshot`.

| Vista | Estado que documenta la captura |
| --- | --- |
| [Notificaciones](guia-laboratorio/NotificationView.png) | Solicitud de permiso disponible y formulario vacío con campos de título, subtítulo y cuerpo. |
| [Consultas](guia-laboratorio/QueryTestView.png) | Selector de operación y acciones para consultar o cargar datos. |
| [Horarios](docentehub/ScheduleView.png) | Campo de pregunta vacío antes de consultar a Gemma. |

La repetición de las pruebas terminó con código 0. [Salida de Firestore Emulator](firestore-emulator-2026-12-04.txt) · [Matriz por funcionalidad](informe-detallado.md) · [Nueva ejecución de iOS](https://github.com/SHEILA-DIAZ/Lab15-Movil/actions/runs/47401344042).
