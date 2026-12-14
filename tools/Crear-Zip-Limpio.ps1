$ErrorActionPreference='Stop'
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$zip=Join-Path (Split-Path -Parent $root) ('MasterMartini-Compartir-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'.zip')
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archivo=[IO.File]::Open($zip,[IO.FileMode]::CreateNew)
$salida=New-Object IO.Compression.ZipArchive($archivo,[IO.Compression.ZipArchiveMode]::Create,$false)
try {
    Get-ChildItem -LiteralPath $root -Recurse -File -Force | ForEach-Object {
        $rel=$_.FullName.Substring($root.Length+1).Replace('\','/')
        if($rel -match '(^|/)(work|build|target|\.git|\.gradle|\.kotlin|\.idea)(/|$)'){return}
        if($_.Name -in @('ACCESO_ADMIN.txt','CONEXION_MYSQL.txt','DIAGNOSTICO.txt','local.properties','signing.properties') -or $_.Extension -in @('.jks','.keystore','.log')){return}
        if($_.Name -like '.env*' -and $_.Name -ne '.env.example'){return}
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($salida,$_.FullName,$rel,[IO.Compression.CompressionLevel]::Optimal)
    }
} finally {$salida.Dispose();$archivo.Dispose()}
Write-Output "ZIP limpio creado: $zip"
Write-Output 'Comparte este ZIP, no una compresion manual de la carpeta work o sus cuentas.'
