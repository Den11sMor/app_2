# Master Martini 2.4

**Equipo 7: Luis Cid y Denis Morales.** Aplicación Android en Kotlin y Jetpack Compose, con backend Spring Boot y base MySQL. Entrega del examen: 14/12/2026, 19:00 (Chile).

## Repositorios y entrega

- Android: https://github.com/Den11sMor/app_2
- Backend: https://github.com/Den11sMor/backend_app
- [Descargar APK firmado 2.4](app/release/MasterMartini-API-2.4-release.apk).
- [Instrucciones del profesor](docs/INSTRUCCIONES_PROFESOR.pdf) y [guía de pruebas](docs/GUIA_USUARIO.pdf).

Los PDF describen el ZIP completo entregado en AVA, que incluye Java, MySQL y el JAR. **Download ZIP de este repositorio contiene fuentes y APK; no incluye esas dependencias ni el backend.** Para ejecutar esa descarga seguir el apartado siguiente. GitHub no mantiene encendidos Spring Boot ni MySQL.

## Ejecutar desde GitHub en Windows

1. Descargar o clonar ambos repositorios en carpetas hermanas llamadas `app_2` y `backend_app`. Extraer completamente; no ejecutar dentro del ZIP. Abrir en Android Studio **app_2**, la carpeta con `settings.gradle.kts`.
2. Instalar Android Studio compatible con AGP 9.3.3/Gradle 9.5.0, Android SDK 37, Build Tools 36.0.0 y Platform Tools. Para Gradle se probó JDK 17. El backend requiere un **JDK 21 o superior** para compilar las fuentes. Instalar MySQL Server 8.4; HeidiSQL y Workbench son clientes y no bastan. La primera compilación requiere internet, espacio libre y licencias del SDK aceptadas.
3. En `app_2`, ejecutar **INICIAR.cmd**. Detecta las instalaciones, crea una base privada, compila el backend con Maven si falta el JAR y espera su disponibilidad. Si MySQL está en otra ruta, abrir PowerShell aquí y ejecutar `$env:MYSQL_BIN='C:/ruta/mysql/bin'` antes de `./INICIAR.cmd`.
4. Esperar que cursos, recetas y videos indiquen **OK**. Se abre `ACCESO_ADMIN.txt`: contiene el correo y contraseña de administrador creados para ese PC. **VER_ADMIN.cmd** vuelve a mostrarlo. No existe una contraseña universal ni es necesario editar archivos fuente para entrar.
5. Encender un solo emulador o conectar un teléfono autorizado por USB con depuración. Ejecutar **CONECTAR_APP.cmd**: instala el APK firmado y conecta el dispositivo al servidor. Mantener el USB y los servicios activos. El nombre del APK instalado es **Master Martini API**.
6. Para ejecutar fuentes con el botón Run, usar antes **CONECTAR_CODIGO.cmd** y seleccionar el Android iniciado. Debug se puede compilar sin el JKS privado.
7. Para terminar, **DETENER.cmd** detiene únicamente los servicios de esta carpeta, conservando sus datos.

Estos botones usan MySQL `127.0.0.1:13317` y backend `127.0.0.1:18080`. En Android se configura `http://127.0.0.1:8080/`: ADB redirige ese puerto al 18080 del PC. **INICIAR_EXAMEN.cmd** es el arranque por terminal con parámetros y puertos predeterminados antiguos; para esta guía usar **INICIAR.cmd**. `GET http://127.0.0.1:18080/api/estado` comprueba la conexión MySQL real. Si falta algo se informa; no continuar como si el inicio hubiera finalizado.

## Funcionalidades y arquitectura

- Cursos, recetas y videos: consultar, crear, editar y eliminar contenidos del servidor, con validación por campo.
- Registro, login JWT, perfil, favoritos y persistencia local Room. MVVM con StateFlow separa pantalla, estado y repositorios. Retrofit comunica Android con Spring Boot; JPA persiste en MySQL.
- Recuperación con código personal de un uso, mostrado al registrarse y regenerable verificando contraseña. El servidor guarda solo su hash. El usuario debe conservarlo; no se simula un correo enviado. Cinco errores bloquean la recuperación durante quince minutos; cambiar contraseña invalida sesiones anteriores.
- Cuatro roles: Administrador gestiona todos los contenidos y roles; Instructor cursos/videos; Editor recetas; Estudiante consulta. La UI y Spring Security comprueban permisos. El registro público siempre crea Estudiante: para probar escritura usar el Admin generado.
- TheMealDB: búsqueda y detalle de recetas externas, con cliente separado que no envía el JWT propio. Requiere internet; el contenido original está en inglés.
- Cámara con permiso al usarla, selector de galería y exportación del código personal con selector de archivos. Denegar o cancelar conserva la app operativa. No se solicita acceso general a todo el almacenamiento.
- Barra de navegación persistente, estados de carga y errores, temporizador y reproducción de videos.

## Endpoints

| Servicio | Métodos y rutas |
|---|---|
| CRUD propio | GET/POST `/api/cursos`, `/api/recetas`, `/api/videos`; GET/PUT/DELETE de cada ruta con `/{id}` |
| Usuarios | POST `/api/usuarios/registro`, POST `/api/usuarios/login`; GET/PUT `/api/usuarios/me` |
| Roles | GET `/api/usuarios`, PUT `/api/usuarios/{id}/rol` (Administrador) |
| Recuperación | POST `/api/usuarios/recuperacion-codigo`, POST `/api/usuarios/recuperar` |
| Disponibilidad | GET `/api/estado` (200 con base disponible; 503 si falla) |
| TheMealDB | `https://www.themealdb.com/api/json/v1/1/search.php?s=...` y `lookup.php?i=...` |

La configuración Retrofit está en `data/remote/NetworkModule.kt`. [Roles, recuperación y permisos](docs/ROLES_RECUPERACION_PERMISOS.md). MySQL es la base del backend, separada del almacenamiento Room del teléfono. VER_MYSQL.cmd muestra los datos privados para visualizar las tablas en HeidiSQL o Workbench; no publicarlos.

## Pruebas

Con INICIAR.cmd completado, desde Android:

```powershell
./gradlew.bat :app:testDebugUnitTest :app:coberturaLogica -PliveApi=true -PliveBackend=true
```

Desde backend_app, con JDK 21 o superior: `./mvnw.cmd verify`. Sin los flags live, las dos pruebas HTTP opcionales de Android se omiten expresamente. [Resultados y alcance](docs/RESULTADOS_ENTREGA_2_4.md).

## APK y firma

APK firmado actual: **app/release/MasterMartini-API-2.4-release.apk**, versión 2.4, código 7, paquete `com.mastermartini.app.integracion`. Compilado con Gradle/Android SDK y firma v2 verificada. Certificado SHA-256: `21445e3cb59acd6ea1fb8f06717956614691d9cf747ac8bca5ec6f2dfd0202b9`.

El almacén original se llama **mastermartini-release.jks**, alias **mastermartini**. Su ubicación privada la indica `storeFile` en **signing.properties** del equipo responsable; está excluido de Git. `signing.properties.example` explica storeFile, storePassword, keyAlias y keyPassword. Las contraseñas y el JKS no se publican. Para generar una actualización Release se necesita la misma llave privada y `./gradlew.bat :app:assembleRelease`, o Build > Generate Signed App Bundle or APK > APK > Choose existing > Release. Resultado: `app/build/outputs/apk/release/app-release.apk`. [Detalles de firma](docs/FIRMA_APK_EXAMEN.md).

## Colaboración y entrega

El historial conserva los aportes de ambos integrantes; no se reescribe ni se atribuye trabajo a otra persona. Trello fue dispensado por el profesor según la confirmación del equipo. AVA requiere una entrega grupal y el formulario individual de **cada estudiante** con nombre, equipo 7 y Master Martini. Presentación y defensa se entregan en su apartado correspondiente. No realizar cambios de GitHub después del cierre.
