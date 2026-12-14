$ErrorActionPreference='Stop'
$proyecto=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$config=Get-Content -LiteralPath (Join-Path $proyecto 'work/mysql-local/credenciales.json') -Raw|ConvertFrom-Json
$ruta=Join-Path $proyecto 'CONEXION_MYSQL.txt'
$texto="CONEXION MYSQL LOCAL DE ESTA INSTALACION`r`n`r`nHost: 127.0.0.1`r`nPuerto: $($config.puerto)`r`nUsuario: $($config.usuario)`r`nContrasena: $($config.clave)`r`nBase: master_martini`r`n`r`nEsta es la clave de MySQL, no la del usuario Admin de la app. No compartas este archivo.`r`n"
[IO.File]::WriteAllText($ruta,$texto,(New-Object Text.UTF8Encoding($false)))
Start-Process notepad.exe -ArgumentList @(('"'+$ruta+'"')) -WindowStyle Normal
