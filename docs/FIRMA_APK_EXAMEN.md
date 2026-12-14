# Firma del APK 2.4

El APK se compiló con Gradle y Android SDK mediante assembleRelease. Android Studio utiliza ese mismo sistema de compilación; la firma se verifica por el certificado, no por la herramienta que pulsó el botón.

La llave original se llama **mastermartini-release.jks** y el alias es **mastermartini**. Su ubicación concreta en el PC del responsable está en `storeFile` dentro de `signing.properties`, que es privado y está excluido del repositorio. El ejemplo público usa C:/ruta/privada/mastermartini-release.jks para que cada equipo lo configure sin publicar rutas privadas ni contraseñas. El ZIP público no incluye el JKS.

- storeFile: ruta del archivo que contiene el almacén de claves.
- storePassword: contraseña del almacén, no su ubicación.
- keyAlias: nombre de la entrada de la clave dentro del almacén.
- keyPassword: contraseña de esa clave privada.

`app/build.gradle.kts` carga estas propiedades con Properties y configura signingConfigs/entrega. El buildType release usa esa configuración. La llave privada del JKS firma el APK; el certificado público permite verificarlo. El APK conserva el certificado anterior para poder actualizar instalaciones de la misma versión de aplicación.

Para hacerlo desde Android Studio: Build > Generate Signed App Bundle or APK > APK > seleccionar el módulo app > Choose existing para el JKS original > completar las contraseñas y alias en privado > Release > generar. No crear otro JKS para actualizar esta app. También se puede usar `./gradlew.bat :app:assembleRelease` con signing.properties configurado.

Resultado al compilar: `app/build/outputs/apk/release/app-release.apk`. En el repositorio: app/release/MasterMartini-API-2.4-release.apk. En el paquete entregable: `ejecutables/MasterMartini-API-2.4-release.apk`. Versión 2.4, código 7, paquete com.mastermartini.app.integracion. Apksigner verificó firma v2 y el certificado SHA-256 21445e3cb59acd6ea1fb8f06717956614691d9cf747ac8bca5ec6f2dfd0202b9.

Debug no necesita el JKS privado: se comprobó compilar Debug desde la carpeta limpia de entrega. Si el profesor requiere recibir la llave de firma, usar un canal privado y acordar el acceso con el responsable; no publicar el JKS ni las contraseñas en GitHub.
