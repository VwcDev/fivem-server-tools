@echo off
setlocal EnableExtensions

:: clear-cache.bat [server-data path]
:: Wipes the server cache folder. Fixes most "resource won't
:: update / old files still streaming" problems.

set "DATA_DIR=C:\FXServer\server-data"
if exist "%~dp0config.bat" call "%~dp0config.bat"
if not "%~1"=="" set "DATA_DIR=%~1"

set "CACHE=%DATA_DIR%\cache"

tasklist /fi "imagename eq FXServer.exe" 2>nul | find /i "FXServer.exe" >nul
if not errorlevel 1 (
    echo [x] FXServer is still running - stop it first.
    exit /b 1
)

if not exist "%CACHE%\" (
    echo [i] no cache folder at "%CACHE%" - nothing to do.
    exit /b 0
)

for /f %%m in ('powershell -NoProfile -Command "[math]::Round(((Get-ChildItem -LiteralPath '%CACHE%' -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum / 1MB), 1)"') do set "MB=%%m"

rd /s /q "%CACHE%"
if exist "%CACHE%\" (
    echo [x] couldn't remove everything, some files are locked.
    exit /b 1
)

echo [ok] cache cleared - freed %MB% MB
exit /b 0
