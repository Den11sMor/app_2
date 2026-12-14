param([string]$MySqlBin='',[string]$DirectorioDatos=(Join-Path $PSScriptRoot '../work/mysql-local'),[int]$Puerto=3307)
$ErrorActionPreference='Stop'
. "$PSScriptRoot/Entorno.ps1"
$MySqlBin=Get-MMMySqlBin -Preferido $MySqlBin
$configLocal=Join-Path $PSScriptRoot '../work/mysql-local/credenciales.json'
if(!$PSBoundParameters.ContainsKey('DirectorioDatos') -and (Test-Path -LiteralPath $configLocal)) {
    $previa=Get-Content -LiteralPath $configLocal -Raw | ConvertFrom-Json
    if($previa.directorioDatos){$DirectorioDatos=$previa.directorioDatos}
}
$DirectorioDatos=[IO.Path]::GetFullPath($DirectorioDatos)
$data=Join-Path $DirectorioDatos 'data'
New-Item -ItemType Directory -Force -Path $data | Out-Null
$archivo=Join-Path $DirectorioDatos 'credenciales.json'
$config=$null
if(Test-Path -LiteralPath $archivo) {
    $config=Get-Content -LiteralPath $archivo -Raw | ConvertFrom-Json
    if($config.puerto -and [int]$config.puerto -ne $Puerto){throw "Esta base está configurada en el puerto $($config.puerto). Repite con -Puerto $($config.puerto)."}
}
$conexion=Get-NetTCPConnection -State Listen -LocalPort $Puerto -ErrorAction SilentlyContinue
if($conexion) {
    $proceso=Get-CimInstance Win32_Process -Filter "ProcessId=$($conexion[0].OwningProcess)"
    $comando=[string]$proceso.CommandLine
    if(!$comando -or $comando.Replace('\','/').IndexOf($DirectorioDatos.Replace('\','/'),[StringComparison]::OrdinalIgnoreCase) -lt 0) {
        throw "El puerto $Puerto pertenece a otro servidor. No se detuvo ni modificó. Usa el puerto y configuración correctos o elige un puerto libre."
    }
}
if(!(Test-Path -LiteralPath "$data/auto.cnf")) {
    Write-Output 'MySQL: preparando una base nueva para esta carpeta. El primer inicio puede tardar varios minutos; no cierres esta ventana.'
    if($config){throw 'Hay credenciales, pero falta la base asociada. Conserva ambos archivos y revisa la carpeta de datos; no se creó otra base encima.'}
    if((Get-ChildItem -LiteralPath $data -Force | Measure-Object).Count -gt 0){throw 'La carpeta de datos no está vacía y no parece inicializada. No se sobrescribió. Revisa inicializacion.log.'}
    $base=[IO.Path]::GetDirectoryName($MySqlBin)
    $init=Start-Process -FilePath "$MySqlBin/mysqld.exe" -ArgumentList @('--no-defaults','--initialize-insecure',"--basedir=`"$base`"","--datadir=`"$data`"",'--console') -WindowStyle Hidden -Wait -PassThru -RedirectStandardOutput "$DirectorioDatos/inicializacion.log" -RedirectStandardError "$DirectorioDatos/inicializacion-error.log"
    if($init.ExitCode -ne 0){throw 'No se pudo inicializar MySQL. Revisa inicializacion-error.log. No se eliminó ningún dato.'}
}
if(!$conexion) {
    $base=[IO.Path]::GetDirectoryName($MySqlBin)
    $argumentos=@('--no-defaults',"--basedir=`"$base`"","--datadir=`"$data`"","--port=$Puerto",'--bind-address=127.0.0.1','--mysqlx=OFF',"--log-error=`"$DirectorioDatos/mysql.log`"")
    $procesoMySql=Start-Process -FilePath "$MySqlBin/mysqld.exe" -ArgumentList $argumentos -WindowStyle Hidden -PassThru -RedirectStandardOutput "$DirectorioDatos/salida-servidor.log" -RedirectStandardError "$DirectorioDatos/error-servidor.log"
    $procesoMySql.Id | Set-Content -LiteralPath "$DirectorioDatos/proceso.pid"
}
$administracion=Join-Path $DirectorioDatos 'cliente-administracion.cnf'
if($config) {
    if(!$config.raiz){throw 'La configuración privada no contiene la clave de administración. No se cambiaron contraseñas.'}
    Write-MMUtf8 -Ruta $administracion -Texto "[client]`nuser=root`npassword=$($config.raiz)`nhost=127.0.0.1`nport=$Puerto`n"
}
$inicio=[Diagnostics.Stopwatch]::StartNew()
$listo=$false
while($inicio.Elapsed.TotalSeconds -lt 45) {
    # Windows PowerShell 5 trata stderr nativo como ErrorRecord. Una conexión
    # rechazada durante el arranque debe permitir reintentar, no abortar el script.
    $preferenciaAnterior=$ErrorActionPreference
    try {
        $ErrorActionPreference='Continue'
        if($config){& "$MySqlBin/mysql.exe" "--defaults-extra-file=$administracion" --batch --skip-column-names -e 'SELECT 1' *> "$DirectorioDatos/comprobacion.log"}
        else{& "$MySqlBin/mysql.exe" --no-defaults --host=127.0.0.1 "--port=$Puerto" --user=root --batch --skip-column-names -e 'SELECT 1' *> "$DirectorioDatos/comprobacion.log"}
        $codigoSql=$LASTEXITCODE
    } finally {$ErrorActionPreference=$preferenciaAnterior}
    if($codigoSql -eq 0){$listo=$true;break}
    Start-Sleep -Milliseconds 500
}
if(!$listo){throw 'MySQL no respondió en 45 segundos. Revisa mysql.log y comprobacion.log. No se reiniciaron contraseñas ni se borraron datos.'}
if(!$config) {
    $clave=[Guid]::NewGuid().ToString('N')+[Guid]::NewGuid().ToString('N')
    $raiz=[Guid]::NewGuid().ToString('N')+[Guid]::NewGuid().ToString('N')
    $sql="CREATE DATABASE IF NOT EXISTS master_martini CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; CREATE USER IF NOT EXISTS 'mastermartini'@'127.0.0.1' IDENTIFIED BY '$clave'; GRANT ALL PRIVILEGES ON master_martini.* TO 'mastermartini'@'127.0.0.1'; ALTER USER 'root'@'localhost' IDENTIFIED BY '$raiz';"
    $sql | & "$MySqlBin/mysql.exe" --no-defaults --host=127.0.0.1 "--port=$Puerto" --user=root *> "$DirectorioDatos/configuracion.log"
    if($LASTEXITCODE -ne 0){throw 'No se pudo crear el usuario de la base aislada. Revisa configuracion.log y conserva esta carpeta.'}
    $config=[pscustomobject]@{usuario='mastermartini';clave=$clave;raiz=$raiz;puerto=$Puerto;directorioDatos=$DirectorioDatos;url="jdbc:mysql://127.0.0.1:$Puerto/master_martini?sslMode=DISABLED&allowPublicKeyRetrieval=true&serverTimezone=UTC"}
    Write-MMUtf8 -Ruta $archivo -Texto ($config | ConvertTo-Json)
    Write-MMUtf8 -Ruta $administracion -Texto "[client]`nuser=root`npassword=$raiz`nhost=127.0.0.1`nport=$Puerto`n"
}
# Conserva una referencia local aunque -DirectorioDatos apunte fuera del proyecto.
if([IO.Path]::GetFullPath($configLocal) -ne [IO.Path]::GetFullPath($archivo)) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $configLocal) | Out-Null
    Copy-Item -LiteralPath $archivo -Destination $configLocal
}
Write-Output "MySQL comprobado en 127.0.0.1:$Puerto. Base: master_martini."
Write-Output "Configuración privada local: $archivo"
