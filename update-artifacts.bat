@echo off
setlocal EnableExtensions

:: update-artifacts.bat [recommended|latest]
:: Pulls the FXServer build from the official Cfx changelog API,
:: keeps a copy of your current build, then swaps in the new one.
:: Default channel is "recommended" - only use latest if you need
:: a fix that isn't in recommended yet.

set "FX_DIR=C:\FXServer\server"
if exist "%~dp0config.bat" call "%~dp0config.bat"

set "CHANNEL=%~1"
if "%CHANNEL%"=="" set "CHANNEL=recommended"
if /i not "%CHANNEL%"=="recommended" if /i not "%CHANNEL%"=="latest" (
    echo usage: %~nx0 [recommended^|latest]
    exit /b 1
)

tasklist /fi "imagename eq FXServer.exe" 2>nul | find /i "FXServer.exe" >nul
if not errorlevel 1 (
    echo [x] FXServer is running - stop it before updating.
    exit /b 1
)

set "PS=%TEMP%\fx-update-%RANDOM%.ps1"
> "%PS%" (
    echo $ErrorActionPreference = 'Stop'
    echo $fx = $env:FX_DIR; $ch = $env:CHANNEL.ToLower^(^)
    echo $info = Invoke-RestMethod 'https://changelogs-live.fivem.net/api/changelog/versions/win32/server'
    echo $ver = $info.$ch; $url = $info."${ch}_download"
    echo $cur = ''
    echo if ^(Test-Path "$fx\version.txt"^) { $cur = ^(Get-Content "$fx\version.txt" -Raw^).Trim^(^) }
    echo $shown = 'unknown'; if ^($cur^) { $shown = $cur }
    echo Write-Host "[*] channel: $ch   available: $ver   installed: $shown"
    echo if ^($cur -eq $ver^) { Write-Host '[ok] already up to date'; exit 0 }
    echo $zip = Join-Path $env:TEMP "fxserver-$ver.zip"
    echo Write-Host "[*] downloading build $ver ..."
    echo $ProgressPreference = 'SilentlyContinue'
    echo Invoke-WebRequest $url -OutFile $zip -UseBasicParsing
    echo if ^(Test-Path "$fx\FXServer.exe"^) {
    echo     $bak = "$fx" + "_backup_" + $^(if ^($cur^) {$cur} else {Get-Date -Format yyyyMMdd-HHmm}^)
    echo     if ^(Test-Path $bak^) { Remove-Item $bak -Recurse -Force }
    echo     Write-Host "[*] backing up current build to $bak"
    echo     Copy-Item $fx $bak -Recurse
    echo }
    echo New-Item -ItemType Directory -Force $fx ^| Out-Null
    echo Expand-Archive $zip -DestinationPath $fx -Force
    echo Set-Content "$fx\version.txt" $ver
    echo Remove-Item $zip -Force
    echo Write-Host "[ok] FXServer updated to $ver"
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS%"
set "rc=%errorlevel%"
del "%PS%" >nul 2>&1
exit /b %rc%
