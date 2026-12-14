# Comparación de la versión 2.2 con la pauta del examen

Revisión del 13 de diciembre de 2026. Fuente: PDF 370455319.pdf, siete páginas, más la captura de instrucciones y el anuncio. El PDF corresponde al encargo, que pondera 20 % del EFT. No contiene la pauta detallada de la presentación y defensa del 80 % restante.

La versión 2.2 ejecutó correctamente las comprobaciones registradas. Eso no significa que cumpla todos los requisitos mínimos del PDF recién recibido: faltan cuatro roles con privilegios diferenciados y la recuperación de contraseña.

## Excepción confirmada por el estudiante

Luis indicó que el profesor confirmó también para este examen que Trello no es obligatorio. Se conserva esa indicación; no se requiere crear un tablero para esta revisión. La evidencia real de colaboración mediante GitHub sigue siendo relevante. No inventar tareas, fechas, autores ni actividad pasada.

La entrega es el 14 de diciembre de 2026 según Luis. Falta confirmar la hora exacta. No crear commits ni publicar cambios sin la autorización solicitada por Luis y sin comprobar que se está dentro del plazo.

## Requisitos mínimos con brechas

| Requisito y página | Situación comprobada | Trabajo que falta |
|---|---|---|
| Cuatro roles con permisos diferenciados, p. 3 | Usuario no tiene rol; SecurityConfig exige autenticación, pero no distribuye permisos entre cuatro roles. | Modelar roles, aplicar autorización en el backend y reflejarla en la UI; comprobar accesos permitidos y rechazados. Ocultar botones por sí solo no cumple. |
| Recuperación de contraseña, p. 3 | UsuarioApi y UsuarioController tienen registro, login y listado. No hay ruta, pantalla ni servicio de recuperación. | Crear un flujo completo con verificación de identidad, contraseña nueva validada y pruebas. No permitir restablecer una cuenta solo por conocer su correo. Definir el método antes de implementar. |
| README y entrega pública, p. 5 | Hay instrucciones, endpoints y documentación técnica. La revisión 2.2 todavía es local. No aparecen confirmados los nombres completos de ambos integrantes ni el número de equipo. | Completar datos confirmados, enlaces, APK final y ubicación documentada del JKS privado; publicar solo tras revisar y autorizar, antes del cierre. |
| Presentación | La plantilla anterior tiene campos y ejemplos pendientes. | Completar con evidencia real y cubrir los nueve aspectos del anuncio. Preparar explicación y modificación de código individual. |

Propuesta de roles coherente con la aplicación, pendiente de fijar como regla del negocio:

- Administrador: gestión de cuentas y roles, y todos los contenidos.
- Instructor: crear, editar y eliminar cursos y videos; consultar recetas.
- Editor de recetas: crear, editar y eliminar recetas; consultar cursos y videos.
- Estudiante: consultar contenidos, usar favoritos y gestionar su propio perfil.

El registro público debe crear una cuenta sin privilegios de administración. La asignación de permisos elevados debe quedar protegida. Las pruebas deberán verificar la matriz de permisos y que el backend rechaza operaciones no autorizadas.

## Ponderaciones del encargo y evidencia actual

| Indicador | Peso | Evidencia actual y límite |
|---|---:|---|
| POO | 10 % | ModuloViewModel y sus especializaciones, interfaces de repositorio y herencia JPA JOINED. Se debe explicar herencia y polimorfismo con el código real. |
| Modularidad y persistencia local | 10 % | MVVM, StateFlow, separación de UI, repositorios, Retrofit y Room; pruebas de persistencia aprobadas. |
| Colaboración | 10 % | Historial de GitHub del equipo; revisión nueva pendiente de autorización y publicación. Trello dispensado según la indicación de Luis. |
| Dos recursos nativos | 15 % | Cámara emulada y selector de fotos probados en el APK Release; foto guardada y reemplazada. No se utilizó un teléfono físico. |
| Pantallas y flujos completos | 15 % | Dieciséis pruebas de interfaz aprobadas en 2.2. La recuperación de contraseña exigida por la pauta sigue ausente. Las pruebas anteriores no cubren una función inexistente. |
| Backend y base de datos | 20 % | Spring Boot con MySQL real; CRUD visual de cursos, recetas y videos aprobado, registro y JWT operativos. Faltan permisos por rol y recuperación. La arquitectura actual es un backend modular; no describirlo como varios despliegues independientes. |
| API externa | 5 % | TheMealDB mediante Retrofit; búsqueda y detalle reales comprobados desde Android. |
| Pruebas de lógica de al menos 80 % | 10 % | Android: 78 pruebas, 87,06 % de líneas de lógica. Backend: 55 pruebas, 81,95 % de líneas. Cualquier nueva funcionalidad exige ampliar pruebas y recalcular cobertura. |
| APK firmado | 5 % | APK 2.2 firmado con la llave original; certificado comprobado, instalación, login y consulta reales en Release. La futura versión con roles y recuperación requerirá un APK nuevo. |

Los porcentajes suman 100 %. Los roles y la recuperación son requisitos mínimos transversales, aunque no tengan una fila de ponderación propia. No se puede estimar una nota alta ignorándolos. No se asigna una calificación automática ni se declara cumplida toda la pauta.

## Entrega y defensa

1. Ejecutar antes de la defensa la misma copia y los mismos servicios que se usarán en ella. Preparar Android Studio, MySQL, servidor, dispositivo e informes con anticipación. No depender de descargar y configurar en la sala.
2. Subir el proyecto grupal a AVA; lo realiza un integrante. La pauta exige además la entrega en GitHub público.
3. Cada estudiante debe completar su propio formulario de AVA con nombre completo, número de equipo y proyecto. El PDF advierte 1,0 individual y que no podrá defender si falta el formulario dentro del plazo.
4. Confirmar fecha y hora de cierre y dejar de modificar GitHub después. El PDF advierte 1,0 grupal e individual por cambios al repositorio fuera de plazo.
5. La defensa es individual, máximo 15 minutos por estudiante; incluye comprensión, ejecución y modificaciones de código. El desempeño del compañero no sustituye el dominio propio.
6. Si el proyecto no ejecuta, los ítems posteriores al error se califican con cero según el PDF. La guía de inicio y la prueba de la entrega completa son prioritarias.

El PDF pide APK firmado y ubicación del JKS en la documentación. Se conserva el JKS original y sus contraseñas fuera del repositorio público; documentar su uso y mantener un ejemplo de configuración. Si el docente solicita una copia de la llave, confirmar el canal privado de entrega; no publicar contraseñas en GitHub.

## Orden de corrección

1. Fijar e implementar los cuatro roles y la autorización del servidor y la UI.
2. Definir e implementar recuperación de contraseña con verificación real.
3. Ampliar pruebas, mantener el mínimo de cobertura y verificar todos los roles y la recuperación con MySQL real.
4. Generar y comprobar el APK firmado de la nueva versión; repetir arranque de la entrega completa.
5. Completar README, presentación, evidencias y datos de entrega. Revisar con Luis antes de cualquier commit o publicación.
6. Entregar dentro del plazo y preparar la defensa individual usando la versión final.
