param([string]$BaseUrl='')
$ErrorActionPreference='Stop'
. "$PSScriptRoot/Entorno.ps1"
if(!$BaseUrl){$BaseUrl=Get-MMBaseUrl}
$BaseUrl=$BaseUrl.TrimEnd('/')
$directorio=Join-Path $PSScriptRoot '../work/pruebas'
New-Item -ItemType Directory -Force -Path $directorio | Out-Null
$config=Get-Content -LiteralPath (Join-Path $PSScriptRoot '../work/mysql-local/credenciales.json') -Raw | ConvertFrom-Json
$admin=@{correo=$config.adminCorreo;password=$config.adminClave}
if(!$admin.correo -or !$admin.password){throw 'Falta aprovisionar la cuenta de administración. Reinicia con Iniciar-Backend.ps1.'}
$jwt=$null
for($intento=0;$intento -lt 15;$intento++) {
 try {$sesion=Invoke-RestMethod -Uri "$BaseUrl/api/usuarios/login" -Method Post -ContentType 'application/json' -Body ($admin|ConvertTo-Json);$jwt=$sesion.token;break}
 catch {Start-Sleep -Seconds 1}
}
if(!$jwt){throw 'No se pudo iniciar sesión con la cuenta inicial privada. Revisa la configuración; no se mostró la contraseña.'}
$admin | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $directorio 'cuenta-admin.json')
$archivoAcceso=Join-Path $PSScriptRoot '../ACCESO_ADMIN.txt'
$textoAcceso="MASTER MARTINI - ACCESO LOCAL DE ESTA INSTALACION`r`n`r`nUsuario: $($admin.correo)`r`nContrasena: $($admin.password)`r`n`r`nServidor: $BaseUrl`r`nEn Android usar http://127.0.0.1:8080/ con CONECTAR_APP.cmd.`r`nEste archivo es privado. No se incluye en el ZIP para compartir.`r`n"
Write-MMUtf8 -Ruta $archivoAcceso -Texto $textoAcceso
Write-Output 'Acceso Admin preparado: abre ACCESO_ADMIN.txt o VER_ADMIN.cmd en esta carpeta.'

& (Join-Path $PSScriptRoot 'Cargar-Ejemplos.ps1') -BaseUrl $BaseUrl -Token $jwt
& (Join-Path $PSScriptRoot 'Probar-Crud.ps1') -BaseUrl $BaseUrl -Token $jwt
$cuentas=@()
foreach($rol in @('INSTRUCTOR','EDITOR','ESTUDIANTE')) {
 $archivo=Join-Path $directorio ("cuenta-"+$rol.ToLower()+'.json')
 if(Test-Path -LiteralPath $archivo){$cuenta=Get-Content -LiteralPath $archivo -Raw|ConvertFrom-Json}
 else {
  $cuenta=[pscustomobject]@{correo=($rol.ToLower()+'.'+[DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()+'@mastermartini.test');password=('Demo2026'+[Guid]::NewGuid().ToString('N'))}
  $datos=@{nombre=('Cuenta '+$rol);correo=$cuenta.correo;telefono='912345678';password=$cuenta.password;intereses=@('Cocina')}
  Invoke-RestMethod -Uri "$BaseUrl/api/usuarios/registro" -Method Post -ContentType 'application/json; charset=utf-8' -Body ($datos|ConvertTo-Json) | Out-Null
  $cuenta|ConvertTo-Json|Set-Content -LiteralPath $archivo
 }
 $sesion=Invoke-RestMethod -Uri "$BaseUrl/api/usuarios/login" -Method Post -ContentType 'application/json' -Body ($cuenta|ConvertTo-Json)
 if($sesion.usuario.rol -ne $rol) {
  Invoke-RestMethod -Uri ("$BaseUrl/api/usuarios/"+$sesion.usuario.idUsuario+'/rol') -Method Put -Headers @{Authorization="Bearer $jwt"} -ContentType 'application/json' -Body (@{rol=$rol}|ConvertTo-Json) | Out-Null
  $sesion=Invoke-RestMethod -Uri "$BaseUrl/api/usuarios/login" -Method Post -ContentType 'application/json' -Body ($cuenta|ConvertTo-Json)
 }
 if($sesion.usuario.rol -ne $rol){throw 'El servidor no confirmó el rol de prueba'}
 $cuentas+=[pscustomobject]@{rol=$rol;archivo=$archivo}
}
# Compatibilidad del archivo usado en la guía anterior: ahora corresponde a la cuenta administrativa de demostración.
$admin|ConvertTo-Json|Set-Content -LiteralPath (Join-Path $directorio 'cuenta-demo.json')
Write-Output 'Registro, JWT y CRUD real comprobados. Hay cuatro roles preparados.'
Write-Output "Cuentas ficticias privadas: $directorio. Usa Copiar-Cuenta.ps1 para copiar un dato sin mostrar contraseñas."
