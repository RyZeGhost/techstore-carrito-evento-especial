@echo off
setlocal
set "RAIZ=%~dp0"
set "PY=%RAIZ%.venv\Scripts\python.exe"
set "KIT=%RAIZ%carrito_evento_especial"

if not exist "%PY%" (
  echo No se encontro Python: "%PY%"
  exit /b 1
)

start "Motor imperativo" /d "%KIT%" powershell -NoProfile -NoExit -Command "& '%PY%' '%KIT%\imperativo.py'"
start "Motor POO" /d "%KIT%" powershell -NoProfile -NoExit -Command "& '%PY%' '%KIT%\poo.py'"
start "Motor funcional" /d "%KIT%" powershell -NoProfile -NoExit -Command "& '%PY%' '%KIT%\funcional.py'"

echo.
echo Se abrieron tres terminales con los motores.
echo Cada ventana permanece abierta al terminar (PowerShell -NoExit).
endlocal
exit /b 0
