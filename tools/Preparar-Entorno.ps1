param([string]$Sdk='',[string]$JavaHome='')
$ErrorActionPreference='Stop'
. "$PSScriptRoot/Entorno.ps1"
$proyecto=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$sdkLocal=Get-MMSdk -Preferido $Sdk -Compilar
$javaLocal=Get-MMJavaHome -Minimo 17 -Preferido $JavaHome
# local.properties y .gradle son propios de este equipo y estan excluidos de Git.
Write-MMUtf8 -Ruta "$proyecto/local.properties" -Texto ('sdk.dir='+$sdkLocal.Replace('\','/').Replace(':','\:')+"`n")
New-Item -ItemType Directory -Force -Path "$proyecto/.gradle" | Out-Null
Write-MMUtf8 -Ruta "$proyecto/.gradle/config.properties" -Texto ('java.home='+$javaLocal.Replace('\','/').Replace(':','\:')+"`n")
$plataformas37=@('platforms/android-37/android.jar','platforms/android-37.0/android.jar')
if(!($plataformas37 | Where-Object {Test-Path -LiteralPath (Join-Path $sdkLocal $_)})) {
    throw 'Falta Android API 37. En Tools > SDK Manager instala la plataforma y acepta sus licencias.'
}
foreach($requisito in @('build-tools/36.0.0/aapt.exe','platform-tools/adb.exe')) {
    if(!(Test-Path -LiteralPath (Join-Path $sdkLocal $requisito))) {
        throw "Falta $requisito. En Tools > SDK Manager instala Android API 37 y Android SDK Build Tools 36.0.0. Acepta sus licencias y repite este script."
    }
}
$env:JAVA_HOME=$javaLocal
$env:ANDROID_HOME=$sdkLocal
Write-Output "SDK localizado: $sdkLocal"
Write-Output "Java para Android: $javaLocal"
Write-Output 'Entorno Android preparado. Abre esta carpeta, la que contiene settings.gradle.kts, y pulsa Sync Now.'
$unidades=@($proyecto,$sdkLocal,$env:USERPROFILE) | Where-Object {$_} | ForEach-Object {[IO.Path]::GetPathRoot($_).Substring(0,1)} | Select-Object -Unique
foreach($unidad in $unidades) {
    if((Get-PSDrive -Name $unidad).Free -lt 4GB){Write-Warning "Hay menos de 4 GB libres en $unidad`. Compilar o iniciar un emulador puede fallar por falta de espacio. Revisa también la unidad del SDK y los cachés, aunque el proyecto esté en otra unidad."}
}
