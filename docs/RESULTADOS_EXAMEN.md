# Resultados de la revisión 2.3

Equipo 7: Luis Cid y Denis Morales. Revisión local del 13/12/2026, sin commits ni publicaciones. Fuentes de partida: Android main ba235b1 y backend main 33bdf0e. La evidencia histórica 2.2 se conserva en RESULTADOS_EXAMEN_2_2.md.

- Android: **90 pruebas**, cero fallos, errores u omisiones; liveApi=true y liveBackend=true, con HTTP real hacia Spring Boot/MySQL y TheMealDB.
- Lógica Android: **808/924 líneas, 87,45 %**. Alcance de coberturaLogica: ViewModels, repositorios, utilidades, modelos con comportamiento y configuración de red. No es cobertura completa de Compose.
- Backend: **73 pruebas**, cero fallos, errores u omisiones; Maven verify aprobado. Cobertura: **678/812 líneas, 83,50 %**, con umbral mínimo 80 % verificado por JaCoCo.
- Las pruebas automáticas del backend usan H2. Además, las quince operaciones CRUD pasaron mediante HTTP contra **MySQL 8.4 real** en el puerto 3317.
- Interfaz Android: **18 casos aprobados**, cero fallos u omisiones, en Android 15 API 35, emulador propio con aceleración Hardware. backendReal=true. Incluye CRUD visual de los tres módulos, matriz de cuatro roles, recuperación desde la pantalla, registro/login, API externa, persistencia, barra inferior y videos.
- Las pruebas instrumentadas usan Debug de estas mismas fuentes. APK Release 2.3, versionCode 6, generado con assembleRelease; firma v2 válida y certificado SHA-256 21445e3cb59acd6ea1fb8f06717956614691d9cf747ac8bca5ec6f2dfd0202b9, igual a la llave previa.

El conjunto nuevo prueba también límites de contraseña BCrypt, recuperación con código de un uso, bloqueo temporal por intentos, invalidación de sesiones, autorización por rol y actualización del perfil propio en servidor.

## Límites y trabajo restante de entrega

La base comprobada está en este PC y es externa a Room, accedida mediante Spring Boot. Esto corresponde a la separación de almacenamiento local y base de microservicios de la pauta. No se exige expresamente alojamiento en internet y no se acreditó ese despliegue opcional. No se utilizó un teléfono físico. No confundir una cámara emulada con una cámara física.

Las comprobaciones nativas adicionales del APK Release están aprobadas y se documentan en INTERFAZ_EXAMEN.md. La entrega en D:/MasterMartini-Examen-2.3 inició con una base nueva y repitió las quince operaciones CRUD en OK. Un segundo inicio conservó los datos y repitió los chequeos. Además, assembleDebug compiló desde esa copia limpia, sin JKS ni signing.properties: 38 tareas ejecutadas, BUILD SUCCESSFUL. La prueba de instalación posterior desde esa copia se detuvo correctamente al no encontrar el emulador conectado; no se instaló en otro dispositivo. La instalación y los recursos nativos Release ya se habían comprobado antes en el emulador, como se detalla en INTERFAZ_EXAMEN.md. La revisión y autorización de publicación del equipo y los formularios individuales de AVA siguen siendo necesarios antes del cierre del 14/12 a las 19:00. No se garantiza una calificación.

## Casos instrumentados aprobados

- com.mastermartini.app.FlujoAppTest.registroFavoritosPerfilYSesionFuncionan
- com.mastermartini.app.FlujosRemotosTest.recetaCrudDesdeLaInterfaz
- com.mastermartini.app.FlujosRemotosTest.temporizadorSeConservaAlRecrearLaPantalla
- com.mastermartini.app.FlujosRemotosTest.registroLoginRemotoYRechazoDeClaveIncorrecta
- com.mastermartini.app.FlujosRemotosTest.fotoSeReduceYSeGuardaEnElPerfil
- com.mastermartini.app.FlujosRemotosTest.servidorInaccesibleMuestraErrorSinCerrarLaApp
- com.mastermartini.app.FlujosRemotosTest.recuperarDesdeLaPantallaCambiaLaClaveReal
- com.mastermartini.app.FlujosRemotosTest.videoCrudYReproduccionRemota
- com.mastermartini.app.FlujosRemotosTest.cuatroRolesMuestranSoloLasAccionesPermitidas
- com.mastermartini.app.FlujosRemotosTest.apiExternaMuestraResultadosDetalleYBusquedaVacia
- com.mastermartini.app.FlujosRemotosTest.cursoCrudDesdeLaInterfaz
- com.mastermartini.app.NavegacionTest.barraPermaneceEnCatalogosDetallesYPerfilSinPermisosDeEscritura
- com.mastermartini.app.PersistenciaTest.archivoDeBaseDeDatosConservaDatosAlReabrirse
- com.mastermartini.app.PersistenciaTest.perfilEInteresesSeActualizanSinCambiarLaCuenta
- com.mastermartini.app.PersistenciaTest.favoritosSonUnicosYSeSeparanPorUsuario
- com.mastermartini.app.VideosTest.controlesPermitenReproducirPausarYAmpliar
- com.mastermartini.app.VideosTest.ambosVideosTienenImagenSonidoYDuracionReal
- com.mastermartini.app.VideosTest.actualizarCatalogoConservaFavoritosDeLaVersionAnterior
