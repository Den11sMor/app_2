@echo off
if exist "%ProgramFiles%\Android\Android Studio\bin\studio64.exe" goto abrir
echo En Android Studio usa File - Open y selecciona esta carpeta completa.
pause
exit /b
:abrir
start "" "%ProgramFiles%\Android\Android Studio\bin\studio64.exe" "%~dp0"
