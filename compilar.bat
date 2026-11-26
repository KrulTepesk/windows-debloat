@echo off
chcp 65001 >nul
title Compilar o Windows Debloat
cd /d "%~dp0"

echo.
echo   Compilar o Windows Debloat a partir do codigo
echo   ---------------------------------------------
echo.
echo   [1] Gerar o Windows_Debloat.bat
echo   [2] Gerar o .bat e tambem o "Windows Debloat.exe" (baixa o PS2EXE na primeira vez)
echo.
set /p op="  Escolha 1 ou 2: "
echo.

if "%op%"=="2" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1" -Exe
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build.ps1"
)

if errorlevel 1 (
    echo.
    echo   Deu erro. Veja a mensagem acima.
) else (
    echo.
    echo   Pronto. Os arquivos estao na pasta dist.
    start "" "%~dp0dist"
)
echo.
pause
