# Funciones compartidas por los scripts de preparación. No contienen credenciales.
function Get-MMJavaHome {
    param([int]$Minimo=17,[string]$Preferido='',[switch]$Jdk)
    $candidatos=@($Preferido)
    if($Minimo -ge 21){$candidatos+=Join-Path $PSScriptRoot "../runtime/java"}
    $candidatos+=$env:JAVA_HOME
    if($Minimo -le 17){$candidatos+=@(Get-ChildItem "$env:ProgramFiles/Java/jdk-17*" -Directory -ErrorAction SilentlyContinue | ForEach-Object {$_.FullName})}
    $candidatos+=@("$env:ProgramFiles/Android/Android Studio/jbr","$env:LOCALAPPDATA/Programs/Android Studio/jbr")
    foreach($base in @("$env:ProgramFiles/Java","$env:ProgramFiles/Eclipse Adoptium","$env:LOCALAPPDATA/Programs/Eclipse Adoptium")) {
        $candidatos+=@(Get-ChildItem -LiteralPath $base -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | ForEach-Object {$_.FullName})
    }
    foreach($candidato in ($candidatos | Where-Object {$_} | Select-Object -Unique)) {
        if(!(Test-Path -LiteralPath "$candidato/bin/java.exe")){continue}
        $release=Get-Content -LiteralPath "$candidato/release" -Raw -ErrorAction SilentlyContinue
        if($release -match 'JAVA_VERSION="(\d+)(?:\.(\d+))?') {
            $mayor=[int]$Matches[1]
            if($mayor -eq 1){$mayor=[int]$Matches[2]}
            if($mayor -ge $Minimo -and (!$Jdk -or (Test-Path -LiteralPath "$candidato/bin/javac.exe"))){return [IO.Path]::GetFullPath($candidato)}
        }
    }
    throw "No se encontró Java $Minimo o superior. Instala Android Studio/JDK o indica -JavaHome. No cambies archivos Gradle para resolver una ruta de Java."
}

function Get-MMSdk {
    param([string]$Preferido='',[switch]$Compilar)
    foreach($candidato in @($Preferido,$env:ANDROID_HOME,$env:ANDROID_SDK_ROOT,"$env:LOCALAPPDATA/Android/Sdk",(Join-Path $PSScriptRoot '../runtime/android')) | Where-Object {$_} | Select-Object -Unique) {
        if((Test-Path -LiteralPath "$candidato/platform-tools/adb.exe") -and (!$Compilar -or (Test-Path -LiteralPath "$candidato/platforms"))){return [IO.Path]::GetFullPath($candidato)}
    }
    throw 'No se encontró Android SDK. En Android Studio abre Tools > SDK Manager e instala SDK Platform, Build Tools y Platform Tools. Después repite la preparación con -Sdk si elegiste otra carpeta.'
}

function Get-MMMySqlBin {
    param([string]$Preferido='')
    $candidatos=@($Preferido,(Join-Path $PSScriptRoot '../runtime/mysql/bin'),$env:MYSQL_BIN)
    $comando=Get-Command mysqld.exe -ErrorAction SilentlyContinue
    if($comando){$candidatos+=Split-Path -Parent $comando.Source}
    foreach($patron in @('C:/laragon/bin/mysql/*/bin',"$env:ProgramFiles/MySQL/*/bin")) {
        $candidatos+=@(Get-ChildItem -Path $patron -Directory -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | ForEach-Object {$_.FullName})
    }
    foreach($candidato in $candidatos | Where-Object {$_} | Select-Object -Unique) {
        if((Test-Path -LiteralPath "$candidato/mysqld.exe") -and (Test-Path -LiteralPath "$candidato/mysql.exe")){return [IO.Path]::GetFullPath($candidato)}
    }
    throw 'Falta MySQL Server. Instala MySQL 8.4 o Laragon con MySQL y repite indicando -MySqlBin con su carpeta bin. HeidiSQL y Workbench son clientes: por sí solos no instalan el servidor.'
}

function Write-MMUtf8 {
    param([string]$Ruta,[string]$Texto)
    [IO.File]::WriteAllText($Ruta,$Texto,(New-Object System.Text.UTF8Encoding($false)))
}

function Test-MMBackend {
    param([string]$BaseUrl='')
    if(!$BaseUrl){$BaseUrl=Get-MMBaseUrl}
    try {
        $estado=Invoke-RestMethod -Uri ($BaseUrl.TrimEnd('/')+'/api/estado') -TimeoutSec 3 -ErrorAction Stop
        return ($estado.aplicacion -eq 'master-martini' -and $estado.baseDatos -eq 'disponible')
    } catch {return $false}
}

function Get-MMBaseUrl {
    $archivo=Join-Path $PSScriptRoot '../work/servidor.json'
    if(Test-Path -LiteralPath $archivo) {
        $estado=Get-Content -LiteralPath $archivo -Raw|ConvertFrom-Json
        if($estado.PuertoBackend -ge 1024 -and $estado.PuertoBackend -le 65535){return "http://127.0.0.1:$($estado.PuertoBackend)"}
    }
    return 'http://127.0.0.1:8080'
}
