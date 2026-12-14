# Abrir y demostrar Master Martini en el examen

Equipo 7: Luis Cid y Denis Morales. Entrega: 14/12/2026 a las 19:00 (Chile). Esta guía corresponde a Windows y a la revisión 2.3 de diciembre. La app se abre en Android Studio; Spring Boot y MySQL se inician aparte. Descargar GitHub no inicia esos servicios.

## Antes del día del examen

1. Instalar Android Studio y completar su asistente. Esta revisión se probó con **Android Studio 2026.2.1**, **AGP 9.3.3** y **Gradle 9.5.0**; comprobar la compatibilidad antes de usar un IDE antiguo. Abrir **Tools > SDK Manager**, instalar **Android API 37**, **Build Tools 36.0.0** y **Android SDK Platform Tools**, y aceptar licencias. La primera descarga de dependencias requiere internet.
2. Tener Java 17 o superior para Gradle y Java 21 o superior para Spring Boot. El script reconoce el JBR incluido con Android Studio si su versión es suficiente. No usar Java 8 para estos proyectos.
3. Instalar **MySQL Server 8.4**, por ejemplo el incluido en Laragon. HeidiSQL y Workbench son clientes visuales: no reemplazan al servidor. Si MySQL no está en las rutas habituales, usar `-MySqlBin 'C:/ruta/mysql/bin'`.
4. Preferir un celular autorizado si el PC tiene poca RAM. Para el celular, usar un cable de datos, activar Depuración USB y aceptar la autorización. En emulador, preparar con anticipación un **Pixel 5 con Android 15 API 35**, y encender solo uno. La app admite desde API 24; el SDK 37 se usa para compilar, no obliga a usar Android 17 en el dispositivo. El API 37 anterior presentó fallos de System UI en este PC. No crear dispositivos nuevos frente al profesor ni compilar durante su primer arranque. Reservar espacio libre y RAM. En este PC quedó creado **MasterMartini_Examen_API_35**, con gráficos Hardware; abrirlo desde Tools > Device Manager. La aceleración por software presentó bloqueos de System UI.
5. Extraer completamente el ZIP en una carpeta corta como `D:/MasterMartini-Examen`, en una unidad con espacio. No abrir archivos dentro del ZIP. Conservar juntas las carpetas `app_2`, `backend_app` y `ejecutables`.

## Inicio de la demostración

1. Cerrar copias anteriores del backend del mismo proyecto. No cerrar procesos desconocidos ni borrar bases. Para una copia iniciada con estos scripts, `tools/Detener-Examen.ps1` detiene únicamente su backend verificado.
2. En el paquete completo, hacer doble clic en **INICIAR_EXAMEN.cmd**. También existe uno dentro de `app_2`. Ejecuta PowerShell solo para este proceso, sin cambiar permanentemente la política del equipo.
3. Leer los resultados de los pasos: SDK y Java, MySQL aislado, backend y comprobación de CRUD. La base de esta demostración usa **3317**; la base anterior en **3307** se conserva. El backend usa **8080**. Se generan credenciales locales privadas bajo `app_2/work`; no se copian al entregar.
4. Esperar **Backend LISTO** y la tabla de cursos, recetas y videos con sus cinco operaciones en **OK**. El chequeo prepara cuatro cuentas ficticias privadas, elimina sus contenidos temporales y conserva los ejemplos del catálogo.
5. Si no hay dispositivo, el script deja listos los servicios e informa que aún falta conectar Android. Abrir un solo emulador o conectar el celular. Después, desde la carpeta `app_2`, ejecutar `./tools/Conectar-Android.ps1`.
6. El script nombra el dispositivo donde instala **Master Martini API 2.3**. Debe decir **Success**. Si hay dos dispositivos, ejecutar `./tools/Conectar-Android.ps1 -Serial IDENTIFICADOR`, usando el que aparece en `adb devices -l`. No elegir uno al azar.
7. Mantener servicios activos. En celular mantener USB. El script configura `adb reverse`; con esta ruta usar `http://127.0.0.1:8080/` en la app. Si se vuelve a conectar el dispositivo o se reinicia, repetir la conexión.
8. **Para escribir usar Administrador.** Las cuentas públicas nuevas son Estudiante y solo consultan. El inicio prepara cuatro cuentas ficticias. Desde app_2 ejecutar `./tools/Copiar-Cuenta.ps1 -Rol ADMINISTRADOR -Campo correo`, pegar en Correo; luego `./tools/Copiar-Cuenta.ps1 -Rol ADMINISTRADOR -Campo password`, pegar en Contraseña e iniciar sesión. Seleccionar intereses si se solicita. Abrir **Recetas > Gestionar contenidos del servidor**. Crear una receta de prueba, consultarla, editarla, volver a consultar y eliminarla. Repetir en Cursos y Videos. El catálogo local de práctica es otra sección; no prueba la escritura en MySQL.
9. En **Recetas > Explorar recetas reales** buscar `cake` o `chocolate` y abrir un resultado. TheMealDB requiere internet y entrega contenido original en inglés.

## Abrir el código correctamente

1. En Android Studio seleccionar **File > Open** y elegir **app_2**, la carpeta que contiene `settings.gradle.kts`, `gradlew.bat` y la subcarpeta `app`. No seleccionar solo `app`, `src`, `backend_app` o `ejecutables`.
2. Si se solicita confianza para este proyecto, revisar que sea la copia esperada y abrirlo. Pulsar **Sync Now** y esperar a que termine.
3. El inicio genera `local.properties` con el SDK de ese PC y `.gradle/config.properties` con Java. Se ignoran en Git porque son datos de cada equipo. Para prepararlos por separado: `./tools/Preparar-Entorno.ps1`.
4. Si Android Studio pide Gradle JDK: **Settings > Build, Execution, Deployment > Build Tools > Gradle**, seleccionar **GRADLE_LOCAL_JAVA_HOME**; la preparación ya configuró la ruta. No cambiar versiones de Kotlin o Gradle solo para corregir una ubicación.
5. Para ejecutar el código con el triángulo verde, seleccionar el módulo **app** y el dispositivo encendido. Esta es la variante Debug, distinta del APK Release firmado. Antes de probar guardado, ejecutar `./tools/Conectar-Android.ps1 -SoloConexion` para conservar el puente USB.
6. No confundir **Run** del código Android con iniciar el backend: son procesos distintos. El backend se puede mostrar en otra ventana abriendo `backend_app`, pero el arranque preparado ya lo ejecuta.

## Comprobar MySQL y el backend

En el navegador del PC abrir `http://127.0.0.1:8080/api/estado`. Debe responder con `aplicacion: master-martini` y `baseDatos: disponible`. No muestra contraseñas ni datos personales. Esta respuesta no sustituye la prueba CRUD, pero confirma qué servicio está activo.

En HeidiSQL o Workbench crear una conexión a `127.0.0.1`, usuario `mastermartini`, puerto **3317**, base `master_martini`. Las credenciales de esa copia están en su archivo privado `app_2/work/mysql-local/credenciales.json`. No mostrarlas en capturas ni en la presentación.

Abrir `contenidos > Datos` y refrescar con F5 después de guardar desde el servidor. Las recetas aparecen en `contenidos` y tienen una fila asociada en `recetas` con el mismo id. Al editar se conserva el id. Al eliminar la receta de prueba, ya no debe aparecer.

```sql
SELECT id, titulo, tipo FROM contenidos;
```

## Si algo falla

| Mensaje o síntoma | Qué hacer |
|---|---|
| SDK location not found | Ejecutar Preparar-Entorno.ps1 y revisar SDK Manager. |
| Gradle no sincroniza | Revisar la primera causa del panel Build, Java y SDK. Asegurar internet para la primera descarga y que Gradle no esté en modo offline si faltan dependencias. |
| Falta backend_app | Extraer también el backend como carpeta hermana o usar el paquete completo. |
| Falta MySQL | Instalar MySQL Server, no solo Workbench, o indicar su carpeta bin. |
| 3317 ocupado por otro servidor | No borrar nada. Confirmar qué copia sigue encendida y detenerla desde esa copia. También puede indicarse otro puerto con Iniciar-Examen.ps1 -PuertoMySql. |
| 8080 ocupado | Puede estar el backend anterior. No iniciar dos copias. Revisar su diagnóstico y cerrar solo el backend conocido. |
| Error 401 o sesión vencida | Iniciar sesión en modo cuentas del servidor. Una cuenta que existía en otra base no se copia automáticamente. |
| Guardar tarda o falla | Revisar api/estado, la URL y el puente adb reverse. No pulsar Guardar repetidamente. |
| Success pero no veo la app | Leer qué identificador de dispositivo usó el script. Buscar Master Martini API en ese dispositivo. |
| OpenGL Core Profile not supported | En el emulador de demostración seleccionar gráficos Software o iniciarlo con -gpu swiftshader -feature -Vulkan. Este error es del emulador y no requiere actualizar Gradle. |
| Emulador negro, lento o System UI no responde | Es un problema del entorno virtual hasta demostrar lo contrario. Cerrar emuladores extra, liberar RAM y preferir un celular. No borrar sus datos como primer paso. |
| Falta JKS | Para estudiar y ejecutar Debug no se necesita la llave privada Release. Para regenerar el APK firmado sí se requiere el JKS original y sus contraseñas. No crear otra llave para actualizar la instalación existente. |

## Pruebas y entrega

Desde `app_2` con Java correcto: `./gradlew.bat :app:testDebugUnitTest :app:lintDebug :app:assembleDebug :app:coberturaLogica`. Las pruebas HTTP reales se activan con `-PliveApi=true -PliveBackend=true`, con servicios encendidos. No afirmar que se ejecutaron si figuran omitidas.

En `backend_app`, con Java 21 o superior: `./mvnw.cmd verify`. El informe de cobertura está en `target/site/jacoco/index.html` y verifica el mínimo de 80 % de líneas. Las pruebas del backend usan H2; las operaciones del arranque se verifican además con MySQL real.

APK de la entrega: **ejecutables/MasterMartini-API-2.3-release.apk**. JAR: **ejecutables/backend.jar**. Son ejecutables para la demostración; las fuentes están en las otras dos carpetas. `SHA256.txt` permite comprobar que no se alteraron. No se incluyen el JKS, contraseñas, las cuentas del PC ni las bases antiguas.

Para terminar esta copia: `./tools/Detener-Examen.ps1 -ConMySql`. Conserva sus datos. No usar borrado de carpetas para apagar servicios. Si se extrae otra copia del paquete, detener la primera antes de iniciar la segunda.

## Roles, recuperación y permisos de la revisión 2.3

Leer `ROLES_RECUPERACION_PERMISOS.md`. Para probar los roles usar las cuentas INSTRUCTOR, EDITOR y ESTUDIANTE con Copiar-Cuenta.ps1. Instructor gestiona cursos/videos; Editor gestiona recetas; Estudiante consulta; Administrador gestiona todo. Si el rol no permite crear, la ausencia del botón es intencional y el backend también rechaza la operación.

Registrar una cuenta ficticia nueva, guardar el código personal que aparece y confirmar el aviso. En Mi perfil se puede generar otro código verificando la contraseña actual. Cerrar sesión y usar Olvidé mi contraseña con el código para cambiarla. No se envía correo automático: el código debe conservarse antes de necesitar la recuperación.

Para demostrar permisos: Mi perfil > Cámara. Negar una vez y comprobar el aviso; volver a autorizar para tomar la foto. En Galería, el selector de Android autoriza únicamente la imagen seleccionada. Guardar código en un archivo abre el selector del sistema para elegir y autorizar el destino. No se solicita acceso general a todos los archivos.

## Entrega individual y cierre

El paquete grupal y cada formulario individual de AVA deben entregarse antes del 14/12/2026 a las 19:00. Luis confirmó que Trello está dispensado. No hacer cambios en GitHub después del cierre. Esta revisión no se publica sin la autorización de Luis. La presentación y defensa tienen una evaluación separada; no olvidar la plantilla exigida ni estudiar el código real.

## Descarga ZIP y aviso de Git

El ZIP de GitHub no incluye el historial .git. Se dejó de compartir .idea/vcs.xml para evitar Invalid VCS root mapping al abrirlo. Esa configuración la genera cada IDE y no es necesaria para compilar. Clonar con Git conserva el historial; descargar ZIP conserva las fuentes.

En la prueba visible del 13 de diciembre, el modo gráfico host del emulador no encontró un perfil OpenGL compatible. El emulador nuevo arrancó con gráficos por software (swiftshader) y datos en D. Este ajuste pertenece al dispositivo virtual; el APK no requiere cambios por ese fallo.
