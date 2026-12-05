@echo off
setlocal EnableExtensions

:: new-resource.bat <name> [qb|qbx|standalone] [target folder]
::
::   new-resource.bat my_garage qbx
::   new-resource.bat my_hud qb "C:\FXServer\server-data\resources\[local]"
::
:: Creates a ready-to-ensure resource with fxmanifest, config,
:: client/server entry points and a test command.

set "NAME=%~1"
set "FW=%~2"
set "DEST=%~3"
if "%NAME%"=="" goto usage
if "%FW%"=="" set "FW=qb"
if "%DEST%"=="" set "DEST=%CD%"

if /i not "%FW%"=="qb" if /i not "%FW%"=="qbx" if /i not "%FW%"=="standalone" goto usage

echo %NAME%| findstr /r "^[a-zA-Z0-9_-]*$" >nul || (
    echo [x] use letters, numbers, - and _ only for the resource name
    exit /b 1
)

set "R=%DEST%\%NAME%"
if exist "%R%" (
    echo [x] "%R%" already exists
    exit /b 1
)

mkdir "%R%\client" "%R%\server" || exit /b 1

:: ---------- fxmanifest.lua ----------
set "F=%R%\fxmanifest.lua"
>"%F%"  echo fx_version 'cerulean'
>>"%F%" echo game 'gta5'
>>"%F%" echo lua54 'yes'
>>"%F%" echo.
>>"%F%" echo name '%NAME%'
>>"%F%" echo author '%USERNAME%'
>>"%F%" echo version '1.0.0'
>>"%F%" echo.
>>"%F%" echo shared_scripts {
if /i "%FW%"=="qbx" >>"%F%" echo     '@ox_lib/init.lua',
>>"%F%" echo     'config.lua',
>>"%F%" echo }
>>"%F%" echo.
>>"%F%" echo client_scripts {
if /i "%FW%"=="qbx" >>"%F%" echo     '@qbx_core/modules/playerdata.lua',
>>"%F%" echo     'client/*.lua',
>>"%F%" echo }
>>"%F%" echo.
>>"%F%" echo server_scripts {
if /i not "%FW%"=="standalone" >>"%F%" echo     '@oxmysql/lib/MySQL.lua',
>>"%F%" echo     'server/*.lua',
>>"%F%" echo }
if /i "%FW%"=="qb"  >>"%F%" echo.
if /i "%FW%"=="qb"  >>"%F%" echo dependencies { 'qb-core', 'oxmysql' }
if /i "%FW%"=="qbx" >>"%F%" echo.
if /i "%FW%"=="qbx" >>"%F%" echo dependencies { 'qbx_core', 'ox_lib', 'oxmysql' }

:: ---------- config.lua ----------
set "F=%R%\config.lua"
>"%F%"  echo Config = {}
>>"%F%" echo.
>>"%F%" echo Config.Debug = false
>>"%F%" echo Config.Command = '%NAME%'

:: ---------- client/main.lua ----------
set "F=%R%\client\main.lua"
if /i "%FW%"=="qb" (
    >"%F%"  echo local QBCore = exports['qb-core']:GetCoreObject^(^)
    >>"%F%" echo local PlayerData = {}
    >>"%F%" echo.
    >>"%F%" echo RegisterNetEvent^('QBCore:Client:OnPlayerLoaded', function^(^)
    >>"%F%" echo     PlayerData = QBCore.Functions.GetPlayerData^(^)
    >>"%F%" echo end^)
    >>"%F%" echo.
    >>"%F%" echo RegisterNetEvent^('QBCore:Client:OnPlayerUnload', function^(^)
    >>"%F%" echo     PlayerData = {}
    >>"%F%" echo end^)
    >>"%F%" echo.
    >>"%F%" echo RegisterNetEvent^('QBCore:Player:SetPlayerData', function^(data^)
    >>"%F%" echo     PlayerData = data
    >>"%F%" echo end^)
)
if /i "%FW%"=="qbx" (
    >"%F%"  echo -- QBX.PlayerData is kept in sync by @qbx_core/modules/playerdata.lua
    >>"%F%" echo.
    >>"%F%" echo RegisterNetEvent^('QBCore:Client:OnPlayerLoaded', function^(^)
    >>"%F%" echo     if Config.Debug then
    >>"%F%" echo         lib.print.info^(^('loaded as %%s'^):format^(QBX.PlayerData.citizenid^)^)
    >>"%F%" echo     end
    >>"%F%" echo end^)
)
if /i "%FW%"=="standalone" (
    >"%F%"  echo AddEventHandler^('onClientResourceStart', function^(res^)
    >>"%F%" echo     if res ~= GetCurrentResourceName^(^) then return end
    >>"%F%" echo     if Config.Debug then print^(^('%%s started'^):format^(res^)^) end
    >>"%F%" echo end^)
)

:: ---------- server/main.lua ----------
set "F=%R%\server\main.lua"
if /i "%FW%"=="qb" (
    >"%F%"  echo local QBCore = exports['qb-core']:GetCoreObject^(^)
    >>"%F%" echo.
    >>"%F%" echo QBCore.Commands.Add^(Config.Command, 'test command for %NAME%', {}, false, function^(source^)
    >>"%F%" echo     local Player = QBCore.Functions.GetPlayer^(source^)
    >>"%F%" echo     if not Player then return end
    >>"%F%" echo     TriggerClientEvent^('QBCore:Notify', source, ^('citizenid: %%s'^):format^(Player.PlayerData.citizenid^), 'success'^)
    >>"%F%" echo end^)
)
if /i "%FW%"=="qbx" (
    >"%F%"  echo lib.addCommand^(Config.Command, { help = 'test command for %NAME%' }, function^(source^)
    >>"%F%" echo     local player = exports.qbx_core:GetPlayer^(source^)
    >>"%F%" echo     if not player then return end
    >>"%F%" echo     exports.qbx_core:Notify^(source, ^('citizenid: %%s'^):format^(player.PlayerData.citizenid^), 'success'^)
    >>"%F%" echo end^)
)
if /i "%FW%"=="standalone" (
    >"%F%"  echo RegisterCommand^(Config.Command, function^(source^)
    >>"%F%" echo     print^(^('%%s used /%%s'^):format^(GetPlayerName^(source^) or 'console', Config.Command^)^)
    >>"%F%" echo end, false^)
)

echo [ok] created %R%  ^(%FW%^)
echo      add "ensure %NAME%" to your server.cfg
exit /b 0

:usage
echo usage: %~nx0 ^<name^> [qb^|qbx^|standalone] [target folder]
exit /b 1
