# Verificación de la entrega 2.4 — 14/12/2026

- Se extrajo el ZIP limpio en una ruta nueva de Descargas. El arranque creó una base MySQL nueva usando el Java 21 y MySQL 8.4 incluidos en el paquete completo. Login Admin, cuatro roles y las quince operaciones HTTP CRUD de cursos, recetas y videos finalizaron correctamente. Reinicio de la copia anterior también conservó datos.
- Desde las fuentes extraídas: **90 pruebas Android, cero fallos, errores u omisiones**, con liveApi=true y liveBackend=true. Gradle testDebugUnitTest y coberturaLogica terminaron BUILD SUCCESSFUL. Cobertura de lógica: **808/924 líneas (87,45%)**; no equivale a toda la interfaz Compose.
- Dos casos instrumentados 2.4 aprobados en Android 15 API 35: InicioEntregaTest.conexionNuevaRenuevaLaSesionSinBorrarElUsuarioLocal y FlujosRemotosTest.recetaCrudDesdeLaInterfaz. Comprueban renovación de sesión sin borrar cuenta local y CRUD visual real en MySQL. Se corrigió el selector de scroll del test para elegir el contenedor vertical.
- APK Release 2.4, código 7: assembleRelease aprobado, firma v2 verificada con el mismo certificado original; instalación y apertura aprobadas usando el ADB incluido en el ZIP. No se utilizó un teléfono físico.
- Backend: **73 pruebas aprobadas**, cobertura JaCoCo **678/812 líneas (83,50%)**, Maven verify. Corresponde a las fuentes del backend verificadas el 13/12/2026, sin cambios funcionales posteriores. Sus tests usan H2; las verificaciones HTTP de esta entrega usan MySQL real.
- Los **18 casos instrumentados de la revisión 2.3** son evidencia histórica; no se presentan como 18 casos repetidos de 2.4. Véase RESULTADOS_EXAMEN.md e INTERFAZ_EXAMEN.md.

El arranque y los casos actuales pasaron en este PC desde la extracción nueva. La prueba en el PC de Denis es independiente y no se declara aprobada sin su confirmación. Los problemas del dispositivo virtual y la falta de dependencias deben resolverse antes de evaluar la app. No se garantiza una calificación.
