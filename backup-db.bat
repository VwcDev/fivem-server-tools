@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: backup-db.bat
:: Dumps the server database to backups\<db>_<date>.zip and
:: deletes backups older than KEEP_DAYS. Works with MySQL and
:: MariaDB (XAMPP, Laragon, standalone installs).
::
:: Run it from Task Scheduler every few hours and forget about it.

set "DB_HOST=127.0.0.1"
set "DB_PORT=3306"
set "DB_USER=root"
set "DB_PASS="
set "DB_NAME=qbcore"
set "KEEP_DAYS=14"
set "OUT_DIR=%~dp0backups"
set "MYSQLDUMP="

if exist "%~dp0config.bat" call "%~dp0config.bat"

:: find mysqldump if not set
if not defined MYSQLDUMP (
    for /f "delims=" %%p in ('where mysqldump 2^>nul') do if not defined MYSQLDUMP set "MYSQLDUMP=%%p"
)
if not defined MYSQLDUMP (
    for %%d in ("C:\xampp\mysql\bin" "C:\laragon\bin\mysql\*" "C:\Program Files\MariaDB*" "C:\Program Files\MySQL\MySQL Server*") do (
        for /d %%e in (%%d) do (
            if not defined MYSQLDUMP if exist "%%~e\mysqldump.exe" set "MYSQLDUMP=%%~e\mysqldump.exe"
            if not defined MYSQLDUMP if exist "%%~e\bin\mysqldump.exe" set "MYSQLDUMP=%%~e\bin\mysqldump.exe"
        )
        if not defined MYSQLDUMP if exist "%%~d\mysqldump.exe" set "MYSQLDUMP=%%~d\mysqldump.exe"
    )
)
if not defined MYSQLDUMP (
    echo [x] mysqldump not found. set MYSQLDUMP to the full path of mysqldump.exe
    exit /b 1
)

if not exist "%OUT_DIR%" mkdir "%OUT_DIR%"

for /f %%t in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HH-mm"') do set "STAMP=%%t"
set "SQL=%OUT_DIR%\%DB_NAME%_%STAMP%.sql"

echo [*] dumping %DB_NAME% from %DB_HOST%:%DB_PORT% ...
:: password goes through env so it doesn't show up in the process list
set "MYSQL_PWD=%DB_PASS%"
"%MYSQLDUMP%" -h %DB_HOST% -P %DB_PORT% -u %DB_USER% --single-transaction --routines --triggers --events --default-character-set=utf8mb4 --result-file="%SQL%" %DB_NAME%
set "rc=%errorlevel%"
set "MYSQL_PWD="

if not "%rc%"=="0" (
    echo [x] mysqldump failed ^(exit %rc%^) - check user/password/db name
    if exist "%SQL%" del "%SQL%"
    exit /b %rc%
)

powershell -NoProfile -Command "Compress-Archive -LiteralPath '%SQL%' -DestinationPath '%SQL:.sql=.zip%' -CompressionLevel Optimal -Force" && del "%SQL%"

for %%f in ("%SQL:.sql=.zip%") do echo [ok] %%~nxf  ^(%%~zf bytes^)

:: retention
forfiles /p "%OUT_DIR%" /m "%DB_NAME%_*.zip" /d -%KEEP_DAYS% /c "cmd /c del @path & echo [-] removed old backup @file" 2>nul

exit /b 0
