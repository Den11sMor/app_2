# Comparación de la revisión 2.3 con la pauta

Equipo 7: Luis Cid y Denis Morales. PDF 370455319.pdf, siete páginas, instrucciones y anuncio. Encargo 20 % del EFT; presentación/defensa 80 % con plantilla propia. Entrega confirmada 14/12/2026, 19:00 (Chile).

| Requisito | Implementación y evidencia |
|---|---|
| POO y modularidad | Herencia JOINED de contenidos en JPA; ModuloViewModel compartido y especializaciones; interfaces de repositorio, inyección y separación MVVM. |
| Persistencia local y externa | Room en Android; Spring Boot/JPA/MySQL real para CRUD. La pauta llama externo a la base de los microservicios; no exige expresamente alojarla en internet. Configuración de alojamiento por entorno disponible como opción. |
| Cuatro roles | Administrador, Instructor, Editor y Estudiante; permisos distintos en UI y servidor. Registro público siempre Estudiante. |
| Recuperación | Código personal de un uso, hash en servidor, contraseña BCrypt, límite de intentos e invalidación de sesiones. No se simula envío de emails. |
| Formularios y navegación | Validación por campo y máximo de longitudes, errores de red, estado ocupado, confirmación de eliminación, barra inferior compartida. |
| Animaciones | AnimatedVisibility y respuestas de carga/estado en pantallas Compose; reproducción de videos. |
| Recursos nativos | Cámara con solicitud de permiso, selector de fotos con acceso limitado, FileProvider y selector de archivos para guardar el código. |
| API externa | TheMealDB mediante Retrofit separado, sin JWT propio, con búsqueda y detalle. |
| Pruebas | Informes y alcance en RESULTADOS_EXAMEN.md; tests unitarios, integración HTTP y pruebas visuales separadas. |
| APK y documentación | APK Release 2.3 firmado con la llave original; fuentes de ambos proyectos e instrucciones de inicio. JKS y contraseñas privados y excluidos del repositorio. |
| Colaboración | Historial real de GitHub conservado; cambios del examen aún locales. Trello dispensado por confirmación de Luis. |

## Pendientes que no debe ocultar la entrega

- El alojamiento en internet no figura como condición explícita de esta pauta. Si el profesor lo solicita adicionalmente, configurar y verificar ese despliegue. El requisito de separar Room y la base del backend se prueba con MySQL real.
- Revisar con Luis y Denis los cambios y autorizar cualquier commit o publicación antes del cierre.
- Entregar el paquete grupal y **cada formulario individual de AVA**; la pauta advierte 1,0 si falta y no permite defender.
- Preparar la presentación con los nueve aspectos del anuncio y practicar la defensa individual. La pauta permite preguntar, ejecutar y modificar código.

Si el proyecto no ejecuta, los ítems posteriores al fallo pueden quedar en cero según la pauta. Por eso se debe probar el paquete extraído y dejar servicios y dispositivo listos antes de entrar. Las pruebas aprobadas no permiten garantizar una nota.
