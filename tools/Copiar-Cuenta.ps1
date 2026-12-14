param([ValidateSet('ADMINISTRADOR','INSTRUCTOR','EDITOR','ESTUDIANTE')][string]$Rol='ADMINISTRADOR',[ValidateSet('correo','password')][string]$Campo='correo')
$ErrorActionPreference='Stop'
$nombre=if($Rol -eq 'ADMINISTRADOR'){'admin'}else{$Rol.ToLower()}
$archivo=Join-Path $PSScriptRoot ("../work/pruebas/cuenta-$nombre.json")
if(!(Test-Path -LiteralPath $archivo)){throw 'Ejecuta primero Iniciar-Examen.ps1 para preparar las cuentas ficticias.'}
$cuenta=Get-Content -LiteralPath $archivo -Raw|ConvertFrom-Json
Set-Clipboard -Value $cuenta.$Campo
Write-Output "$Campo de $Rol copiado. Pégalo en el campo de la app; no publiques este dato."
