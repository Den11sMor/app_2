# Roles, recuperación y permisos, versión 2.3

Equipo 7, Luis Cid y Denis Morales.

## Qué mostrar al profesor

| Rol | Consultar contenidos | Crear, editar y eliminar | Administrar usuarios |
|---|---|---|---|
| Administrador | Los tres módulos | Cursos, recetas y videos | Sí |
| Instructor | Los tres módulos | Cursos y videos | No |
| Editor | Los tres módulos | Recetas | No |
| Estudiante | Los tres módulos | Ninguno | No |

En Android: `RolUsuario.kt`, `ModuloScreen.kt`, `CuentaPanel.kt`. En Spring Boot: `SecurityConfig.java` controla las rutas; `AutenticacionActual.java` carga rol, estado y versión de sesión desde MySQL en cada petición autenticada. El JWT identifica al usuario; la autoridad efectiva se verifica en la base. `CuentasService.java` evita quitar el último administrador.

El registro no acepta un rol del cliente. `AdministradorInicial.java` crea la primera cuenta solo si se configuraron APP_ADMIN_EMAIL y APP_ADMIN_PASSWORD en privado. No cambia la contraseña de cuentas existentes. La demostración genera credenciales locales aleatorias, nunca una contraseña pública común.

## Recuperación real

1. Registrar una cuenta del servidor. Se muestra un código de recuperación personal. Copiarlo y guardarlo; se puede iniciar con ese usuario después de confirmar el aviso.
2. Para generar otro: Mi perfil > Seguridad y recuperación > Contraseña actual > Generar código. Se invalida el anterior.
3. Guardar código en un archivo abre el selector de Android. Elegir dónde guardarlo y confirmar. Copiar código es otra opción. No compartir ese archivo en GitHub.
4. Cerrar sesión, pulsar Olvidé mi contraseña, completar correo, código, nueva clave y repetición.
5. La nueva clave debe tener ocho caracteres o más, letras y números, con máximo 72 bytes UTF-8 por BCrypt. Después iniciar sesión de nuevo. El código usado y los tokens anteriores ya no sirven.

El backend guarda SHA-256 del código, no el código visible, y BCrypt de la contraseña. Tras cinco códigos incorrectos bloquea la recuperación quince minutos. Si nunca se guardó un código válido, esta versión no tiene recuperación automática por correo ni un atajo inseguro basado solo en conocer el email.

Endpoints: GET/PUT `/api/usuarios/me`; GET `/api/usuarios` y PUT `/api/usuarios/{id}/rol` solo Administrador; POST `/api/usuarios/recuperacion-codigo` autenticado con contraseña actual; POST `/api/usuarios/recuperar` sin sesión, con código y nueva contraseña.

## Recursos nativos y autorización

- Cámara: `AndroidManifest.xml` declara CAMERA y cámara opcional; `PerfilScreen.kt` comprueba el permiso y usa RequestPermission al pulsar Cámara. Solo abre TakePicture si se autorizó. Si se niega, muestra un aviso y permite continuar. Tras negarlo permanentemente se puede habilitar desde Ajustes de Android.
- Galería: PickVisualMedia abre el selector del sistema. La selección concede acceso a esa foto, no a toda la biblioteca. Cancelar no cambia la foto guardada. No requiere READ_MEDIA_IMAGES ni acceso general al almacenamiento.
- Archivos: CreateDocument permite elegir el archivo para el código personal. Android concede acceso a ese destino. Las fotos de perfil se conservan en almacenamiento privado; no requieren MANAGE_EXTERNAL_STORAGE.
- FileProvider comparte con la cámara una URI temporal, no abre todos los archivos de la aplicación.

Android recomienda pedir autorización al usar la función, no pedir todos los permisos al arrancar: https://developer.android.com/training/permissions/requesting
Selector de fotos: https://developer.android.com/training/data-storage/shared/photo-picker

## Base local frente a externa

La pauta define almacenamiento externo como la base de datos de los microservicios. Room almacena datos locales en Android; MySQL es una base separada, consumida mediante Spring Boot. La separación se demuestra aunque los servicios estén en el mismo PC. La pauta no exige expresamente alojamiento en internet. Un alojamiento accesible por internet sería una mejora opcional y necesitaría dirección y credenciales privadas; GitHub no lo sustituye. La aplicación nunca recibe la contraseña de MySQL: habla con Spring Boot mediante HTTP/HTTPS y JWT.
