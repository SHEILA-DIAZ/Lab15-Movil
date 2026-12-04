# Evidencias del Laboratorio 15

| Carpeta | Pruebas funcionales previstas |
| --- | --- |
| [DocenteHub](docentehub/) | Acceso y cierre de sesión con Google, formulario, listado, documentos en Firestore, filtro por departamento, consulta de recientes y respuesta de Gemma. |
| [Guía de laboratorio](guia-laboratorio/) | Sesión, perfil y apellido, contador antes y después del envío, perfil en Firestore, capabilities, permiso y notificación local con subtítulo, publicaciones y siete consultas. |

Estado de la revisión local. Swift 6.4 aceptó la sintaxis de ambos proyectos. `plutil` aceptó ambos archivos `project.pbxproj`, ambos archivos Info.plist y el archivo de entitlements. El análisis de tipos local de AIService en Windows se interrumpió por falta de encabezados del toolchain de C. Los resultados de compilación y de arranque se publican en [GitHub Actions](https://github.com/SHEILA-DIAZ/Lab15-Movil/actions/workflows/ios.yml).

Una captura de arranque sin credenciales documenta el inicio del binario. Las pruebas de Google, Firestore, notificaciones locales en la app y OpenWebUI requieren configuración y ejecución funcional.
