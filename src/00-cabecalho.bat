<# :
@echo off
:: abre o powershell com a interface. nao mexer aqui
set "SELF=%~f0"
set "DEBLOAT_ELEVADO=%~1"
powershell -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -Command "$s=[IO.File]::ReadAllText($env:SELF,[Text.Encoding]::UTF8); iex $s"
exit /b
#>
