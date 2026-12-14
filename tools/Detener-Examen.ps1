param([switch]$ConMySql)
$ErrorActionPreference='Stop'
$proyecto=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$registro=Join-Path $proyecto 'work/backend/proceso.pid'
if(Test-Path -LiteralPath $registro) {
    $pidBackend=[int](Get-Content -LiteralPath $registro -Raw).Trim()
    $p=Get-CimInstance Win32_Process -Filter "ProcessId=$pidBackend"
    if($p) {
        $carpetaEsperada=(Join-Path $proyecto 'work/backend').Replace([char]92,[char]47)
        $comando=([string]$p.CommandLine).Replace([char]92,[char]47)
        if($p.Name -ne 'java.exe' -or !$comando.Contains($carpetaEsperada)){throw 'El PID fue reutilizado por otro programa. No se detuvo ese proceso.'}
        Stop-Process -Id $pidBackend -ErrorAction Stop
        Write-Output 'Backend de esta carpeta detenido. Los datos se conservan.'
    } else {Write-Output 'El backend de esta carpeta ya estaba detenido.'}
} else {Write-Output 'Esta carpeta no tiene un backend iniciado con estos scripts.'}
if($ConMySql) {
    . "$PSScriptRoot/Entorno.ps1"
    $config=Join-Path $proyecto 'work/mysql-local/credenciales.json'
    if(!(Test-Path -LiteralPath $config)){throw 'No hay configuración privada de la base. No se detuvo otro MySQL.'}
    $datos=Get-Content -LiteralPath $config -Raw | ConvertFrom-Json
    $carpeta=if($datos.directorioDatos){$datos.directorioDatos}else{Split-Path -Parent $config}
    $cliente=Join-Path $carpeta 'cliente-administracion.cnf'
    if(!(Test-Path -LiteralPath $cliente)){throw 'Falta la configuración de administración; no se cambió ningún servidor.'}
    $bin=Get-MMMySqlBin
    & "$bin/mysqladmin.exe" "--defaults-extra-file=$cliente" shutdown
    if($LASTEXITCODE -ne 0){throw 'No se pudo apagar esta base. No se borraron archivos.'}
    Write-Output 'MySQL de la demostración detenido de forma ordenada. Se conservan tablas y registros.'
}
