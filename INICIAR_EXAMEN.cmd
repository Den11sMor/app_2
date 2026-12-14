@echo off
cd /d "%~dp0"
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\Iniciar-Examen.ps1" %*
if errorlevel 1 echo No se completo el inicio. Revisa el error anterior antes de abrir la app.
pause
