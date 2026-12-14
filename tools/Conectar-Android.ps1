param([string]$Sdk='',[string]$Apk='',[string]$Serial='',[switch]$SoloConexion)
$ErrorActionPreference='Stop'
. "$PSScriptRoot/Entorno.ps1"
$Sdk=Get-MMSdk -Preferido $Sdk
$adb=Join-Path $Sdk 'platform-tools/adb.exe'
if(!(Test-MMBackend)){throw 'El backend o MySQL no están listos. Ejecuta Iniciar-Examen.ps1 antes de probar registros, login y guardado.'}
$lineas=@(& $adb devices -l)
$dispositivos=@($lineas | Where-Object {$_ -match '^\S+\s+device(?:\s|$)'})
if(!$Serial) {
    if($dispositivos.Count -ne 1){
        $lineas | Write-Output
        throw 'Debe haber un dispositivo autorizado. Si aparecen celular y emulador, indica -Serial con el identificador correcto. Si dice unauthorized, desbloquea el teléfono y acepta Depuración USB. Si no aparece, revisa cable y controlador USB.'
    }
    $Serial=($dispositivos[0] -split '\s+')[0]
}
if(!($dispositivos | Where-Object {($_ -split '\s+')[0] -eq $Serial})){throw "El dispositivo $Serial no está conectado y autorizado. No se instaló en otro dispositivo."}
$arrancado=(& $adb -s $Serial shell getprop sys.boot_completed 2>$null | Out-String).Trim()
if($arrancado -ne '1'){throw 'Android todavía está arrancando. Espera al inicio del teléfono y repite. No abras otro emulador.'}
$puertoServidor=([uri](Get-MMBaseUrl)).Port
& $adb -s $Serial reverse tcp:8080 "tcp:$puertoServidor"
if($LASTEXITCODE -ne 0){throw 'No se pudo conectar este dispositivo con el servidor del PC.'}
if($SoloConexion){Write-Output "Conexión lista para $Serial. En la app usa http://127.0.0.1:8080/.";return}
if(!$Apk) {
    foreach($candidato in @((Join-Path $PSScriptRoot '../ejecutables/MasterMartini-API-2.4-release.apk'),(Join-Path $PSScriptRoot '../../ejecutables/MasterMartini-API-2.4-release.apk'),(Join-Path $PSScriptRoot '../app/release/MasterMartini-API-2.4-release.apk'),(Join-Path $PSScriptRoot '../app/build/outputs/apk/release/app-release.apk'))) {
        if(Test-Path -LiteralPath $candidato){$Apk=$candidato;break}
    }
}
if(!$Apk -or !(Test-Path -LiteralPath $Apk)){throw 'No se encontró el APK 2.4. Indica -Apk con el archivo firmado o usa -SoloConexion para ejecutar desde Android Studio.'}
Write-Output "Instalando en $Serial. Se conserva la app y sus datos si la firma coincide."
& $adb -s $Serial install -r $Apk
if($LASTEXITCODE -ne 0){throw 'Falló la instalación. Revisa el error anterior. No se desinstaló ni borró ninguna app.'}
& $adb -s $Serial shell am force-stop com.mastermartini.app.integracion
& $adb -s $Serial shell am start -n com.mastermartini.app.integracion/com.mastermartini.app.MainActivity --ez conexionLocalNueva true
if($LASTEXITCODE -ne 0){throw 'La instalación terminó, pero no se pudo abrir Master Martini API. Busca ese nombre en el dispositivo seleccionado.'}
Write-Output "Master Martini API 2.4 instalado y abierto en $Serial."
Write-Output 'Mantén el backend activo. Si es celular físico, conserva el USB y la depuración. Entra a Gestionar contenidos del servidor para crear y guardar en MySQL.'
