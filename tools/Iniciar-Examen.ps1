param([string]$MySqlBin='',[string]$BackendPath='',[string]$Sdk='',[string]$Serial='',[int]$PuertoMySql=3317,[int]$PuertoBackend=8080,[switch]$SinAndroid,[switch]$SinPruebaCrud,[switch]$SinPrepararAndroid)
$ErrorActionPreference='Stop'
. "$PSScriptRoot/Entorno.ps1"
$proyecto=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
try {
    Write-Output 'PASO 1 DE 4  Preparar Android si hay un SDK instalado'
    if(!$SinPrepararAndroid) {
        try { & "$PSScriptRoot/Preparar-Entorno.ps1" -Sdk $Sdk }
        catch { Write-Warning ("Android: "+$_.Exception.Message);Write-Output 'El servidor se puede iniciar igualmente. El SDK se requiere para compilar el codigo, no para ejecutar el APK ya firmado.' }
    }
    if((Test-Path -LiteralPath "$proyecto/runtime/VC_redist.x64.exe") -and !(Test-Path -LiteralPath "$env:WINDIR/System32/vcruntime140_1.dll")) {
        throw 'Falta Microsoft Visual C++ Runtime. Ejecuta runtime/VC_redist.x64.exe y vuelve a abrir INICIAR.cmd.'
    }
    Write-Output 'PASO 2 DE 4  Preparar MySQL privado para esta carpeta'
    & "$PSScriptRoot/Preparar-MySQL-Local.ps1" -MySqlBin $MySqlBin -Puerto $PuertoMySql
    Write-Output 'PASO 3 DE 4  Iniciar Spring Boot y comprobar la base'
    & "$PSScriptRoot/Iniciar-Backend.ps1" -BackendPath $BackendPath -Puerto $PuertoBackend
    if(!$SinPruebaCrud){& "$PSScriptRoot/Probar-Servidor.ps1" -BaseUrl (Get-MMBaseUrl)}
    Write-Output 'PASO 4 DE 4  Conectar un Android autorizado'
    if(!$SinAndroid) {
        try {
            $sdkLocal=Get-MMSdk -Preferido $Sdk
            $conectados=@(& "$sdkLocal/platform-tools/adb.exe" devices | Where-Object {$_ -match '^\S+\s+device(?:\s|$)'})
            if($Serial -or $conectados.Count -eq 1){& "$PSScriptRoot/Conectar-Android.ps1" -Sdk $sdkLocal -Serial $Serial}
            else{Write-Output 'SERVIDOR LISTO. Abre un emulador o conecta un telefono y ejecuta CONECTAR_APP.cmd.'}
        } catch {Write-Warning $_.Exception.Message}
    }
    Write-Output 'LISTO. Consulta ACCESO_ADMIN.txt para entrar a la app. Conserva esta ventana abierta.'
} catch {
    $mensaje='No termino la preparacion: '+$_.Exception.Message
    Write-MMUtf8 -Ruta (Join-Path $proyecto 'DIAGNOSTICO.txt') -Texto ($mensaje+"`r`nCarpeta: "+$proyecto+"`r`nRevisa work/backend/servidor.log y work/mysql-local/mysql.log. No se imprimieron contrasenas.")
    throw $mensaje
}
