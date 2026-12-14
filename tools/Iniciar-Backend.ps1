param([string]$Configuracion=(Join-Path $PSScriptRoot '../work/mysql-local/credenciales.json'),[string]$BackendPath='',[string]$JavaHome='',[string]$JarPath='',[switch]$Recompilar,[int]$Puerto=8080)
$ErrorActionPreference='Stop'
. "$PSScriptRoot/Entorno.ps1"
$proyecto=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$baseUrl="http://127.0.0.1:$Puerto"
$estadoServidor=Join-Path $proyecto 'work/servidor.json'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $estadoServidor)|Out-Null
if(Test-MMBackend -BaseUrl $baseUrl) {
    $conexionExistente=Get-NetTCPConnection -State Listen -LocalPort $Puerto -ErrorAction Stop | Select-Object -First 1
    $procesoExistente=Get-CimInstance Win32_Process -Filter "ProcessId=$($conexionExistente.OwningProcess)"
    $carpetaPropia=($proyecto.Replace('\','/')+'/work/backend/')
    if(([string]$procesoExistente.CommandLine).Replace('\','/').IndexOf($carpetaPropia,[StringComparison]::OrdinalIgnoreCase) -lt 0) {
        throw "El puerto $Puerto pertenece a otra copia de Master Martini. Deten esa copia desde su carpeta; no se reutilizo su base."
    }
    Write-MMUtf8 -Ruta $estadoServidor -Texto (@{PuertoBackend=$Puerto}|ConvertTo-Json)
    Write-Output "El backend de esta carpeta ya responde en $Puerto y su base está disponible."
    return
}
if(Get-NetTCPConnection -State Listen -LocalPort $Puerto -ErrorAction SilentlyContinue){throw "El puerto $Puerto esta ocupado por otro servicio. No se cerro ese proceso."}
$JavaHome=Get-MMJavaHome -Minimo 21 -Preferido $JavaHome -Jdk:$Recompilar
if(!(Test-Path -LiteralPath $Configuracion)){throw 'Falta la configuración privada de MySQL. Ejecuta primero Preparar-MySQL-Local.ps1.'}
$config=Get-Content -LiteralPath $Configuracion -Raw | ConvertFrom-Json
if(!$config.PSObject.Properties['adminCorreo']) {
    $config | Add-Member -NotePropertyName adminCorreo -NotePropertyValue 'admin.local@mastermartini.test'
    $config | Add-Member -NotePropertyName adminClave -NotePropertyValue ('Martini-2026-'+[Guid]::NewGuid().ToString('N').Substring(0,8))
    Write-MMUtf8 -Ruta $Configuracion -Texto ($config | ConvertTo-Json)
}
if(!$config.adminCorreo -or !$config.adminClave){throw 'Falta la cuenta inicial privada de administración. No se creó una contraseña pública.'}
if(!$config.jwtSecret) {
    $bytes=New-Object byte[] 32
    $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
    try{$rng.GetBytes($bytes)}finally{$rng.Dispose()}
    $config | Add-Member -NotePropertyName jwtSecret -NotePropertyValue ([Convert]::ToBase64String($bytes)) -Force
    Write-MMUtf8 -Ruta $Configuracion -Texto ($config | ConvertTo-Json)
}
if(!$JarPath -and !$Recompilar) {
    foreach($relativo in @('ejecutables/backend.jar','../ejecutables/backend.jar')) {
        $preparado=[IO.Path]::GetFullPath((Join-Path $proyecto $relativo))
        if(Test-Path -LiteralPath $preparado){$JarPath=$preparado;break}
    }
}
if(!$JarPath) {
    if(!$BackendPath) {
        $padre=Split-Path -Parent $proyecto
        $candidatos=@(Get-ChildItem -LiteralPath $proyecto,$padre -Directory | Where-Object {$_.Name -like 'backend_app*' -and (Test-Path -LiteralPath (Join-Path $_.FullName 'pom.xml'))})
        if($candidatos.Count -ne 1){throw 'Extrae backend_app junto a Android. Si tiene otro nombre, indica -BackendPath con la carpeta que contiene pom.xml.'}
        $BackendPath=$candidatos[0].FullName
    }
    $BackendPath=[IO.Path]::GetFullPath($BackendPath)
    if(!(Test-Path -LiteralPath "$BackendPath/pom.xml")){throw 'BackendPath debe apuntar a la carpeta que contiene pom.xml.'}
    $JarPath=Join-Path $BackendPath 'target/backend-0.0.1-SNAPSHOT.jar'
    if($Recompilar -or !(Test-Path -LiteralPath $JarPath)) {
        $javaAnterior=$env:JAVA_HOME
        Push-Location $BackendPath
        try {
            $env:JAVA_HOME=$JavaHome
            & ./mvnw.cmd -B -DskipTests package
            if($LASTEXITCODE -ne 0){throw 'Falló Maven. Revisa el mensaje anterior y la conexión para descargar dependencias. No se inició un JAR antiguo.'}
        } finally {$env:JAVA_HOME=$javaAnterior;Pop-Location}
    }
}
$JarPath=[IO.Path]::GetFullPath($JarPath)
if(!(Test-Path -LiteralPath $JarPath)){throw 'No se encontró el JAR. Genera el backend o utiliza el paquete de entrega con ejecutables.'}
$salida=Join-Path $proyecto 'work/backend'
New-Item -ItemType Directory -Force -Path $salida | Out-Null
$variables=@('DB_URL','DB_USERNAME','DB_PASSWORD','JWT_SECRET','SERVER_ADDRESS','PORT','APP_ADMIN_EMAIL','APP_ADMIN_PASSWORD')
$anteriores=@{}
foreach($nombre in $variables){$anteriores[$nombre]=[Environment]::GetEnvironmentVariable($nombre)}
try {
    $env:DB_URL=if($config.urlEquipo){$config.urlEquipo}else{$config.url}
    $env:DB_USERNAME=$config.usuario;$env:DB_PASSWORD=$config.clave;$env:JWT_SECRET=$config.jwtSecret
    $env:SERVER_ADDRESS='127.0.0.1';$env:PORT=[string]$Puerto
    $env:APP_ADMIN_EMAIL=$config.adminCorreo;$env:APP_ADMIN_PASSWORD=$config.adminClave
    if(!$env:DB_URL -or !$env:DB_USERNAME -or !$env:JWT_SECRET){throw 'La configuración privada está incompleta.'}
    $copia=Join-Path $salida ('backend-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.jar')
    Copy-Item -LiteralPath $JarPath -Destination $copia
    $proceso=Start-Process -FilePath "$JavaHome/bin/java.exe" -ArgumentList @('-jar',"`"$copia`"") -WindowStyle Hidden -PassThru -RedirectStandardOutput "$salida/servidor.log" -RedirectStandardError "$salida/errores.log"
    $proceso.Id | Set-Content -LiteralPath "$salida/proceso.pid"
} finally {foreach($nombre in $variables){[Environment]::SetEnvironmentVariable($nombre,$anteriores[$nombre])}}
$inicio=[Diagnostics.Stopwatch]::StartNew()
while($inicio.Elapsed.TotalSeconds -lt 90) {
    if(Test-MMBackend -BaseUrl $baseUrl){
        Write-MMUtf8 -Ruta $estadoServidor -Texto (@{PuertoBackend=$Puerto}|ConvertTo-Json)
        Write-Output "Backend LISTO: Spring Boot responde en $Puerto y MySQL está disponible."
        Write-Output "Diagnóstico: $baseUrl/api/estado"
        return
    }
    $proceso.Refresh()
    if($proceso.HasExited){throw "El backend se cerró. Revisa $salida/servidor.log y errores.log. No intentes instalar la app hasta resolverlo."}
    Start-Sleep -Milliseconds 600
}
throw "El backend no quedó listo en 90 segundos. Revisa $salida/servidor.log. No se afirmó que el arranque fuera correcto."
