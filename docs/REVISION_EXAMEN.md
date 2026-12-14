# Actualización 2.3

La pauta completa se recibió y revisó. Se implementaron cuatro roles y recuperación mediante código personal. Entrega confirmada: **14 de diciembre de 2026 a las 19:00, Chile**. Equipo 7: Luis Cid y Denis Morales. Trello dispensado por el profesor según Luis. La revisión sigue siendo local y requiere autorización antes de publicar.

La revisión histórica de 2.2 que sigue se conserva para identificar qué cambió; los resultados de la nueva versión se registran por separado.

# Revisión frente al anuncio y la plantilla Hito 3

## Actualización tras recibir la pauta completa

Se revisó el PDF de siete páginas. Exige cuatro roles y recuperación de contraseña, que no están implementados en 2.2. Ver [AUDITORIA_RUBRICA_EXAMEN.md](AUDITORIA_RUBRICA_EXAMEN.md). Luis confirmó la dispensa de Trello también para el examen y que la entrega es el 14 de diciembre; falta confirmar la hora. Las menciones siguientes a la rúbrica pendiente corresponden a la revisión previa al PDF.

## Qué se recibió

El anuncio del examen exige proyecto ejecutable, instrucciones de servicios adicionales y uso de la plantilla de presentación. Señala nueve aspectos y advierte que los que no aparezcan en la presentación no podrán evaluarse. El PPTX adjunto tiene 11 diapositivas y notas del presentador. Es una plantilla con ejemplos y campos por completar; no es la rúbrica detallada ni el anexo que cita.

No se conoce todavía el mensaje exacto del fallo del día de la evaluación. No se atribuye ese fallo a una causa única sin evidencia. En una descarga limpia se reprodujo **SDK location not found**. En Windows PowerShell 5 se reprodujo un corte prematuro del arranque de MySQL al intentar conectar antes de que estuviera listo. Ambos se corrigen en la copia de revisión.

## Qué cambia en esta revisión

- Preparación de SDK y Java local sin publicar rutas de un computador.
- Detección de MySQL en rutas instaladas, conservación de bases previas y espera de conexión.
- Diagnóstico público mínimo `/api/estado`, sin secretos, y espera real del backend.
- Arranque repetible, elección del dispositivo y conexión adb reverse.
- Un APK Release identificado por su nombre y un JAR preparado en el paquete completo.
- Guía de descarga, apertura, arranque, pruebas y diagnóstico.

Esta revisión no cambia GitHub automáticamente ni agrega funciones de negocio ajenas a la aplicación. Los resultados vigentes deben leerse en el informe de pruebas que acompaña la entrega.

## Qué evidenciar en la presentación

| Aspecto anunciado | Evidencia real que se debe mostrar | Lugar sugerido en la plantilla |
|---|---|---|
| Diseño y navegación | Pantallas reales y barra inferior; navegación entre vistas. | Diapositiva 7 |
| Validación por campo | Formulario vacío, mensajes, corrección y límite de título; ValidacionesContenido. | 7 o 10 |
| Estado y separación de lógica | ModuloUiState, StateFlow y llamada al Repository. | 5 |
| Animaciones funcionales | Transiciones y aparición de errores; mostrar las que realmente existen. | 7 o 10 |
| API externa y recursos nativos | TheMealDB, cámara delegada y selector de imágenes; permisos y URI reales. | 6 y 7 |
| Spring Boot | CRUD por Retrofit, Controller, Service, JPA y MySQL; registro guardado. | 5 y 10 |
| Programación orientada a objetos | Herencia de ViewModels/repositorios y entidades de contenido; interfaces y polimorfismo. | 5 |
| Pruebas y resultados | Un test explicado y ejecutado; cobertura con alcance y reporte actuales. | 10, ampliar contenido técnico si hace falta |
| APK firmado y documentación | Configuración Release, JKS protegido, alias y APK disponible; guía de arranque. | 6 y 10 |

## Cómo completar el PPTX sin inventar resultados

1. Portada: nombre Master Martini, integrantes, socio formador y datos académicos confirmados.
2. Problema: descripción y evidencia del desafío. Si no hay porcentaje medido, no fabricar un logro.
3. Contexto: organización, usuarios y proceso confirmados con el compañero y la contraparte.
4. Solución: describir recetas, cursos, videos y gestión de contenidos. Las notificaciones son un ejemplo de la plantilla; no presentarlas como implementadas si no lo están.
5. Arquitectura: Compose, MVVM, Room local, Retrofit y backend REST Spring Boot con MySQL. Actualmente es un backend modular; no afirmar despliegue distribuido de microservicios sin haberlo realizado.
6. Requerimientos: capacidades reales, datos ficticios y condiciones de uso. Confirmar con el profesor si sigue dispensado Trello; el anuncio actual no contiene esa excepción.
7. Pantallas: reemplazar los marcos por capturas actuales, legibles y sin datos personales.
8. Valor: usar indicadores medidos o metas explícitas. Distinguir estimación de resultado logrado.
9. Seguridad: describir lo que existe. No afirmar roles de administración, cifrado total en reposo, GPS o notificaciones que no se implementaron. HTTP se usa solo en la demostración local con loopback; la configuración exige HTTPS para servidores remotos. Revisar el texto normativo de ejemplo según las instrucciones del docente.
10. Demostración: ingreso con cuenta ficticia, CRUD real y resultado en MySQL. Incluir explícitamente pruebas, resultados y firma; no basta mostrar pantallas.
11. Cierre: aporte real, integrantes y enlaces accesibles a repositorios/entregables.

Las notas sugieren 3 a 5 minutos, pero los tiempos por diapositiva suman más de cinco; confirmar el tiempo real autorizado y ensayar. La exposición puede ser en orden aleatorio. Mantener todo preparado desde el inicio.

Faltan la rúbrica específica y el anexo citados para confirmar ponderaciones y requisitos que no aparecen en estos adjuntos. La plantilla por sí sola no permite prometer una nota ni declarar todos los criterios cumplidos.
