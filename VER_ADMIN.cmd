@echo off
if not exist "%~dp0ACCESO_ADMIN.txt" goto falta
start "" notepad.exe "%~dp0ACCESO_ADMIN.txt"
exit /b 0
:falta
echo Ejecuta primero INICIAR.cmd y espera SERVIDOR LISTO.
pause
