:: copy this file to config.bat and edit it.
:: every script in this folder reads it, so you set paths once.
:: config.bat is in .gitignore - your db password stays local.

set "FX_DIR=C:\FXServer\server"
set "DATA_DIR=C:\FXServer\server-data"
set "CFG=server.cfg"

set "DB_HOST=127.0.0.1"
set "DB_PORT=3306"
set "DB_USER=root"
set "DB_PASS="
set "DB_NAME=qbcore"
set "KEEP_DAYS=14"
