# Verificación local del examen

Revisión del 13 de diciembre de 2026. Fuentes de partida: Android main ba235b1 y backend main 33bdf0e. Los cambios de esta revisión siguen locales, sin commits ni publicaciones.

## Resultados comprobados

- Android: 78 pruebas, 0 fallos, 0 errores, 0 omitidas. Se activaron liveApi=true y liveBackend=true: incluyeron Retrofit contra Spring Boot/MySQL y TheMealDB reales.
- Cobertura de lógica Android: 713 de 819 líneas, 87,06 %. El alcance es el filtro de lógica definido en coberturaLogica; no es toda la interfaz Compose.
- Backend: 55 pruebas, 0 fallos, 0 errores, 0 omitidas. Cobertura de líneas: 604 de 737, 81,95 %. Verificación Maven aprobada.
- Android Debug y APK de instrumentación compilados. Lint final: 0 errores, con advertencias pendientes.
- La versión 2.2 agrega el retorno al inicio del detalle después de guardar desde formularios largos y protege el archivo nuevo al reemplazar la foto de perfil. La firma del APK final y las pruebas de interfaz se detallan en el informe de interfaz de esta entrega.
- Paquete extraído de fuentes sin cachés ni credenciales en D:/MasterMartini-Examen: inicio completo aprobado con nueva base MySQL 3317 y backend 8080. Registro, login JWT y las 15 operaciones CRUD de cursos/recetas/videos dieron OK.

## Correcciones realizadas

Detección de SDK, Java y MySQL; generación de las rutas locales del PC; espera del inicio de MySQL compatible con Windows PowerShell 5; espera del diagnóstico de Spring Boot y su conexión SQL; selección explícita de dispositivo; comprobación del puente adb reverse; inicio y apagado de los servicios propios; instrucciones y paquete con ambos proyectos y ejecutables. La pantalla de gestión usa un estado de desplazamiento por vista al pasar entre formulario, detalle y listado, para que el resultado del guardado no quede fuera de vista. La prueba de creación y edición exige además que la confirmación esté visible.

El diagnóstico público GET /api/estado ejecuta SELECT 1 y devuelve 503 si la base no responde, sin revelar credenciales ni detalles internos del error. Dos pruebas nuevas verifican ambos resultados. El arranque reconoce su propio proceso y rechaza reutilizar el backend de otra carpeta, para evitar guardar en otra base por accidente; ambos casos se comprobaron sin cerrar el servidor ajeno.

En PerfilViewModel se captura la ruta anterior antes de escribir en Room: el observador puede publicar la nueva foto durante la escritura. Así la limpieza no borra el archivo nuevo. La prueba real guarda y reemplaza una imagen, verifica que la anterior se retire y que la nueva se pueda decodificar y siga referenciada en Room.

## Límites de la verificación

Se reprodujo SDK location not found en una descarga sin local.properties. No hay registro suficiente de la evaluación anterior para afirmar que fuera su única causa. El entorno de esta PC presentó bloqueos de System UI y del primer arranque de procesos en emulación; los intentos fallidos se conservan y no se cuentan como aprobados. El informe de interfaz debe consultarse antes de declarar lista la demostración.

El paquete fue probado con los SDK, Java y MySQL instalados en esta PC. No incorpora esos programas ni todos los cachés Maven/Gradle; otro PC debe completar los requisitos y su primera descarga con anticipación. No se ha validado una instalación limpia en otra computadora física.

La pauta recibida es un anuncio y una plantilla de 11 diapositivas. Falta contrastar la rúbrica detallada o el anexo específico. La presentación de la plantilla todavía debe completarse con datos académicos y evidencia real; no se inventan resultados, roles, notificaciones o despliegue distribuido.
