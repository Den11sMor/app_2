# Conexión y entrega 2.3

Equipo 7: Luis Cid y Denis Morales. Entrega 14/12/2026, 19:00 Chile. Fuentes GitHub: Den11sMor/app_2 y Den11sMor/backend_app. GitHub conserva el código; los servicios se deben iniciar.

## Flujo de datos

Android usa Retrofit para llamar a Spring Boot, que valida, aplica JWT y roles y guarda con JPA en MySQL. Room conserva los datos locales del dispositivo. La pauta llama almacenamiento externo a la base de datos de los microservicios; esta separación no exige expresamente alojamiento en internet.

## Ejecutar en Windows

Extraer app_2, backend_app y ejecutables como carpetas hermanas. Tener Android Studio, SDK 37, Build Tools 36.0.0 y MySQL Server 8.4. Android usa Java 17; backend Java 21 o superior. Ejecutar INICIAR_EXAMEN.cmd. El arranque detecta herramientas, prepara una base propia en 3317 y espera Spring Boot en 8080. Mantiene la base antigua de 3307.

Esperar Backend LISTO y las quince operaciones CRUD en OK. Para detener esta copia: desde app_2, `./tools/Detener-Examen.ps1 -ConMySql`. Conserva sus datos y verifica el proceso antes de detenerlo.

Para Android usar un dispositivo autorizado, `./tools/Conectar-Android.ps1`, mantener USB y servicios activos. El script usa adb reverse; URL de la app http://127.0.0.1:8080/. Si hay varios dispositivos, indicar -Serial; no elegir uno al azar. En Android Studio abrir app_2 y esperar Sync; no abrir solo app o src.

## Cuentas de demostración

El registro público crea un Estudiante. El arranque prepara cuatro cuentas ficticias privadas. Desde app_2, usar `./tools/Copiar-Cuenta.ps1 -Rol ADMINISTRADOR -Campo correo` y después -Campo password; pegar cada dato en su campo. No imprimir ni publicar la configuración. Instructor escribe cursos y videos; Editor escribe recetas; Estudiante solo consulta. Administrador escribe todo y gestiona roles.

MySQL y JWT se configuran en work/mysql-local/credenciales.json; las cuentas ficticias en work/pruebas. Se generan en cada copia y están excluidas de Git y del ZIP público. No copiar bases ni contraseñas de otra instalación.

## Alojar los servicios, opción adicional

Si se quiere acceder sin depender del PC, alojar Spring Boot con HTTPS y configurar una base MySQL alcanzable con TLS. Variables: DB_URL, DB_USERNAME, DB_PASSWORD, JWT_SECRET privado y SERVER_ADDRESS/PORT del alojamiento. APP_ADMIN_EMAIL y APP_ADMIN_PASSWORD aprovisionan la primera cuenta de administración. Nunca incluir secretos en Git ni en Android. El archivo .env.example no se carga automáticamente; es una plantilla del entorno.

La configuración admite ese despliegue, pero no se verificó un servicio alojado en esta revisión. La prueba comprobada utiliza MySQL real del PC y API externa TheMealDB real.

## Firma

El APK final está en ejecutables/MasterMartini-API-2.3-release.apk, o al compilar en app/build/outputs/apk/release/app-release.apk. signing.properties configura el JKS original y sus contraseñas fuera de Git. Debug no requiere esa llave; actualizar Release exige conservar la misma. No publicar el JKS ni las contraseñas.
