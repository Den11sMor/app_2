@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\Iniciar-Examen.ps1" -PuertoMySql 13317 -PuertoBackend 18080 -SinAndroid
if errorlevel 1 goto error
if exist "%~dp0ACCESO_ADMIN.txt" start "" notepad.exe "%~dp0ACCESO_ADMIN.txt"
echo.
echo SERVIDOR LISTO. Ahora abre un Android y pulsa CONECTAR_APP.cmd.
echo Conserva esta ventana abierta durante la prueba.
pause
exit /b 0
:error
echo.
echo No se completo el inicio. Abre DIAGNOSTICO.txt en esta carpeta.
pause
exit /b 1
