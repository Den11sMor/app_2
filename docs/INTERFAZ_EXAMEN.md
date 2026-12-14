# Interfaz y APK 2.3

Se aprobaron 18 pruebas instrumentadas, sin fallos ni omisiones, sobre Android 15 API 35 con aceleración Hardware y adb reverse al backend Spring Boot/MySQL real. Se usó el emulador propio MasterMartini_Examen_API_35. No se utilizó ningún teléfono físico.

Los casos incluyen CRUD visual de cursos, recetas y videos, verificación de consulta después de escribir, recuperación con nueva contraseña real, cuatro roles con acciones visibles según privilegios, registro/login, API externa, temporizador, foto local, navegación, persistencia y reproducción de videos. Las pruebas instrumentadas utilizan Debug de las mismas fuentes.

El APK Release 2.3, versionCode 6, paquete com.mastermartini.app.integracion, se generó con assembleRelease y la llave original. apksigner verificó firma v2 válida, un firmante y el mismo certificado SHA-256 que la versión anterior: 21445e3cb59acd6ea1fb8f06717956614691d9cf747ac8bca5ec6f2dfd0202b9. No se generó una llave de reemplazo.

## Comprobaciones adicionales en Release

- Instalación mediante adb install -r y apertura correctas.
- Login con la cuenta administrativa ficticia privada de esta instalación: correcto.
- Al pulsar Cámara apareció el diálogo de permisos del sistema. Se negó y la app mostró un aviso, conservó el perfil y permitió continuar. Después se autorizó, abrió la cámara virtual, se tomó y confirmó una foto y apareció Foto actualizada.
- Galería abrió el selector del sistema que informa acceso solo a las fotos seleccionadas. Se eligió una imagen de prueba y apareció Foto actualizada.
- En Mi perfil se generó un código con la contraseña actual. Guardar código en un archivo abrió Downloads mediante CreateDocument; se confirmó SAVE y apareció Código guardado en el archivo que elegiste. Se verificó el archivo generado y su formato sin imprimir el código. Las capturas públicas no incluyen el código.
- Lint Debug: 0 errores, 57 advertencias. El reporte conserva los detalles; advertencias no equivalen a errores de compilación.

Estas comprobaciones prueban recursos emulados, no una cámara física. Las dieciocho pruebas automáticas y las comprobaciones manuales del APK se distinguen para no inflar el número de tests.

## Casos automáticos aprobados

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
