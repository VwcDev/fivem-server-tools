@echo off
setlocal EnableExtensions EnableDelayedExpansion
title FXServer

:: ---------------------------------------------------------------
::  start.bat - runs FXServer and brings it back up when it dies.
::  Stops trying if it crashes MAX_CRASHES times in a row, each
::  within CRASH_WINDOW seconds of starting (usually a broken
::  resource or bad cfg - no point looping forever).
::
::  Using txAdmin? You don't need this, txAdmin restarts for you.
:: ---------------------------------------------------------------

set "FX_DIR=C:\FXServer\server"
set "DATA_DIR=C:\FXServer\server-data"
set "CFG=server.cfg"
set "RESTART_DELAY=10"
set "MAX_CRASHES=5"
set "CRASH_WINDOW=120"

if exist "%~dp0config.bat" call "%~dp0config.bat"

if not exist "%FX_DIR%\FXServer.exe" (
    echo [x] FXServer.exe not found in "%FX_DIR%"
    echo     set FX_DIR at the top of this file or in config.bat
    pause
    exit /b 1
)
if not exist "%DATA_DIR%\%CFG%" (
    echo [x] "%DATA_DIR%\%CFG%" does not exist
    pause
    exit /b 1
)

set "LOG=%~dp0restarts.log"
set /a quick=0

:run
call :unix t0
echo.
echo [%date% %time:~0,8%] starting FXServer
>>"%LOG%" echo [%date% %time:~0,8%] start
pushd "%DATA_DIR%"
"%FX_DIR%\FXServer.exe" +exec %CFG%
set "code=%errorlevel%"
popd
call :unix t1
set /a up=t1-t0

>>"%LOG%" echo [%date% %time:~0,8%] stopped - exit code %code%, uptime %up%s

if %up% lss %CRASH_WINDOW% (
    set /a quick+=1
) else (
    set /a quick=0
)

if !quick! geq %MAX_CRASHES% (
    echo.
    echo [x] server died !quick! times in a row within %CRASH_WINDOW%s of starting.
    echo     check the console output above / your last added resource.
    >>"%LOG%" echo [%date% %time:~0,8%] gave up after !quick! quick crashes
    pause
    exit /b 1
)

echo [-] server stopped ^(exit %code%, up %up%s^) - restarting in %RESTART_DELAY%s, ctrl+c to cancel
timeout /t %RESTART_DELAY% >nul
goto run

:unix
for /f %%s in ('powershell -NoProfile -Command "[DateTimeOffset]::UtcNow.ToUnixTimeSeconds()"') do set "%~1=%%s"
exit /b
